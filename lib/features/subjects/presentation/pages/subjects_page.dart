import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/subject.dart';
import '../cubit/subjects_cubit.dart';
import '../cubit/subjects_state.dart';
import '../widgets/subject_form_sheet.dart';
import '../widgets/subject_tile.dart';

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SubjectsCubit>()..watch(),
      child: const _SubjectsView(),
    );
  }
}

class _SubjectsView extends StatelessWidget {
  const _SubjectsView();

  Future<void> _openCreateSheet(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await showModalBottomSheet<SubjectFormResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const SubjectFormSheet(
        title: 'New subject',
        submitLabel: 'Create subject',
      ),
    );
    if (result == null) return;
    await cubit.createSubject(name: result.name, colorValue: result.colorValue);
  }

  Future<void> _openRenameSheet(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await showModalBottomSheet<SubjectFormResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SubjectFormSheet(
        title: 'Rename subject',
        submitLabel: 'Save',
        initialName: subject.name,
        initialColorValue: subject.colorValue,
        showColorPicker: false,
      ),
    );
    if (result == null) return;
    await cubit.renameSubject(subjectId: subject.id, name: result.name);
  }

  Future<void> _confirmDelete(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final count = await cubit.countNotes(subject.id);
    if (count == null || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete subject'),
        content: Text('Delete ${subject.name} and its $count notes?'),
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

    if (confirmed == true) {
      await cubit.deleteSubject(subject.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.profile),
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('New subject'),
      ),
      body: BlocConsumer<SubjectsCubit, SubjectsState>(
        listener: (context, state) {
          if (state.status == SubjectsStatus.failure &&
              state.subjects.isNotEmpty &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) => _buildBody(context, state),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SubjectsState state) {
    if (state.status == SubjectsStatus.initial ||
        state.status == SubjectsStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == SubjectsStatus.failure && state.subjects.isEmpty) {
      return _SubjectsErrorState(
        message: state.errorMessage ?? 'Could not load subjects.',
        onRetry: () => context.read<SubjectsCubit>().watch(),
      );
    }

    if (state.subjects.isEmpty) {
      return _SubjectsEmptyState(onCreate: () => _openCreateSheet(context));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: state.subjects.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final subject = state.subjects[index];
        return SubjectTile(
          subject: subject,
          onTap: () =>
              context.push('/subjects/${subject.id}', extra: subject.name),
          onRename: () => _openRenameSheet(context, subject),
          onDelete: () => _confirmDelete(context, subject),
        );
      },
    );
  }
}

class _SubjectsEmptyState extends StatelessWidget {
  const _SubjectsEmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.menu_book_outlined, size: 48),
            const SizedBox(height: 16),
            Text(
              'No subjects yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Organize your course notes by creating a subject.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onCreate,
              child: const Text('Create your first subject'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectsErrorState extends StatelessWidget {
  const _SubjectsErrorState({required this.message, required this.onRetry});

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
