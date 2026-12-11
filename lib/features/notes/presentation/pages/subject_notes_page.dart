import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';
import '../widgets/note_tile.dart';

enum _SubjectNotesAction { newNote, profile }

class SubjectNotesPage extends StatelessWidget {
  const SubjectNotesPage({
    super.key,
    required this.subjectId,
    this.subjectName = 'Notes',
  });

  final String subjectId;
  final String subjectName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotesCubit>()..watch(subjectId),
      child: _SubjectNotesView(subjectId: subjectId, subjectName: subjectName),
    );
  }
}

class _SubjectNotesView extends StatelessWidget {
  const _SubjectNotesView({required this.subjectId, required this.subjectName});

  final String subjectId;
  final String subjectName;

  void _openNewNote(BuildContext context) {
    context.push('/subjects/$subjectId/notes/new');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(subjectName),
        actions: [
          PopupMenuButton<_SubjectNotesAction>(
            onSelected: (action) {
              switch (action) {
                case _SubjectNotesAction.newNote:
                  _openNewNote(context);
                case _SubjectNotesAction.profile:
                  context.push(AppRoutes.profile);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _SubjectNotesAction.newNote,
                child: Text('New note'),
              ),
              PopupMenuItem(
                value: _SubjectNotesAction.profile,
                child: Text('Profile'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNewNote(context),
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
      body: BlocConsumer<NotesCubit, NotesState>(
        listener: (context, state) {
          if (state.status == NotesStatus.failure &&
              state.notes.isNotEmpty &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) => _buildBody(context, state),
      ),
    );
  }

  Widget _buildBody(BuildContext context, NotesState state) {
    if (state.status == NotesStatus.initial ||
        state.status == NotesStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == NotesStatus.failure && state.notes.isEmpty) {
      return _NotesErrorState(
        message: state.errorMessage ?? 'Could not load notes.',
        onRetry: () => context.read<NotesCubit>().watch(subjectId),
      );
    }

    if (state.notes.isEmpty) {
      return _NotesEmptyState(onNewNote: () => _openNewNote(context));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: state.notes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final note = state.notes[index];
        return NoteTile(
          note: note,
          onTap: () => context.push('/subjects/$subjectId/notes/${note.id}'),
        );
      },
    );
  }
}

class _NotesEmptyState extends StatelessWidget {
  const _NotesEmptyState({required this.onNewNote});

  final VoidCallback onNewNote;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.note_alt_outlined, size: 48),
            const SizedBox(height: 16),
            Text(
              'No notes yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Write your first note for this subject.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onNewNote, child: const Text('New note')),
          ],
        ),
      ),
    );
  }
}

class _NotesErrorState extends StatelessWidget {
  const _NotesErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
