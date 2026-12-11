import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/note.dart';
import '../../domain/validators/note_validators.dart';
import '../cubit/note_editor_cubit.dart';
import '../cubit/note_editor_state.dart';

class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({super.key, required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<NoteEditorCubit>()..loadNote(subjectId: subjectId, noteId: noteId),
      child: _NoteEditorView(subjectId: subjectId, noteId: noteId),
    );
  }
}

class _NoteEditorView extends StatefulWidget {
  const _NoteEditorView({required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  State<_NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<_NoteEditorView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  String _initialTitle = '';
  String _initialContent = '';
  bool _controllersSynced = false;
  final ValueNotifier<bool> _allowNextPop = ValueNotifier(false);
  late final Listenable _popListenable;

  bool get _isEditing => widget.noteId != null;

  bool get _hasUnsavedChanges =>
      _titleController.text != _initialTitle ||
      _contentController.text != _initialContent;

  @override
  void initState() {
    super.initState();
    _popListenable = Listenable.merge([
      _titleController,
      _contentController,
      _allowNextPop,
    ]);
    _syncNote(context.read<NoteEditorCubit>().state.note);
  }

  @override
  void dispose() {
    _allowNextPop.dispose();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _syncNote(Note? note) {
    if (_controllersSynced || note == null) return;
    _controllersSynced = true;
    _initialTitle = note.title;
    _initialContent = note.content;
    _titleController.text = note.title;
    _contentController.text = note.content;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<NoteEditorCubit>().saveNote(
      subjectId: widget.subjectId,
      noteId: widget.noteId,
      title: _titleController.text,
      content: _contentController.text,
    );
  }

  Future<void> _confirmDelete() async {
    final noteId = widget.noteId;
    if (noteId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note'),
        content: const Text('Delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<NoteEditorCubit>().deleteNote(
        subjectId: widget.subjectId,
        noteId: noteId,
      );
    }
  }

  Future<void> _handleBackAttempt() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    if (discard == true && mounted) {
      _allowNextPop.value = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _returnToList();
      });
    }
  }

  void _returnToList() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/subjects/${widget.subjectId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteEditorCubit, NoteEditorState>(
      listener: (context, state) {
        _syncNote(state.note);
        if (state.status == NoteEditorStatus.saved ||
            state.status == NoteEditorStatus.deleted) {
          _allowNextPop.value = true;
          _returnToList();
        } else if (state.status == NoteEditorStatus.notFound) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'This note was deleted'),
            ),
          );
          _allowNextPop.value = true;
          _returnToList();
        } else if (state.status == NoteEditorStatus.failure &&
            state.errorMessage != null &&
            (!_isEditing || state.note != null)) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final isSaving = state.status == NoteEditorStatus.saving;
        final canUseNoteActions = _isEditing && state.note != null;

        return ListenableBuilder(
          listenable: _popListenable,
          builder: (context, child) {
            final canPop =
                _allowNextPop.value || !_hasUnsavedChanges || isSaving;
            return PopScope(
              canPop: canPop,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) {
                  _handleBackAttempt();
                }
              },
              child: child!,
            );
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            appBar: AppBar(
              title: Text(_isEditing ? 'Edit note' : 'New note'),
              actions: [
                if (canUseNoteActions) ...[
                  TextButton.icon(
                    onPressed: isSaving
                        ? null
                        : () => context.push(
                            '/subjects/${widget.subjectId}/notes/${widget.noteId}/study',
                          ),
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Study'),
                  ),
                  IconButton(
                    onPressed: isSaving ? null : _confirmDelete,
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ],
            ),
            body: _buildBody(context, state, isSaving),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    NoteEditorState state,
    bool isSaving,
  ) {
    if (state.status == NoteEditorStatus.initial ||
        state.status == NoteEditorStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == NoteEditorStatus.failure &&
        _isEditing &&
        state.note == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.errorMessage ?? 'Could not load note.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.read<NoteEditorCubit>().loadNote(
                  subjectId: widget.subjectId,
                  noteId: widget.noteId,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return _NoteEditorForm(
      formKey: _formKey,
      titleController: _titleController,
      contentController: _contentController,
      isSaving: isSaving,
      onSave: _save,
    );
  }
}

class _NoteEditorForm extends StatelessWidget {
  const _NoteEditorForm({
    required this.formKey,
    required this.titleController,
    required this.contentController,
    required this.isSaving,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController contentController;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: titleController,
              enabled: !isSaving,
              maxLength: NoteValidators.maxTitleLength,
              validator: NoteValidators.validateTitle,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: contentController,
              enabled: !isSaving,
              minLines: 8,
              maxLines: 18,
              validator: NoteValidators.validateContent,
              decoration: const InputDecoration(
                labelText: 'Content',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: contentController,
              builder: (context, value, _) {
                final contentLength = value.text.length;
                return Text(
                  '$contentLength / ${NoteValidators.maxContentLength}',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: contentLength > NoteValidators.maxContentLength
                        ? Theme.of(context).colorScheme.error
                        : const Color(0xFF64748B),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: isSaving ? null : onSave,
              child: isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
