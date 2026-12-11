import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/study_hub_cubit.dart';
import '../cubit/summary_cubit.dart';
import '../widgets/flashcards_tab.dart';
import '../widgets/quiz_tab.dart';
import '../widgets/summary_tab.dart';

class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    super.key,
    required this.subjectId,
    required this.noteId,
    this.initialNote,
  });

  final String subjectId;
  final String noteId;
  final Note? initialNote;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StudyHubCubit>(
      create: (_) {
        final cubit = sl<StudyHubCubit>();
        if (initialNote != null) {
          cubit.setInitialNote(initialNote!);
        } else {
          cubit.loadNote(subjectId: subjectId, noteId: noteId);
        }
        return cubit;
      },
      child: _StudyHubView(subjectId: subjectId, noteId: noteId),
    );
  }
}

class _StudyHubView extends StatelessWidget {
  const _StudyHubView({required this.subjectId, required this.noteId});

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudyHubCubit, StudyHubState>(
      builder: (context, state) {
        if (state.status == StudyHubStatus.initial ||
            state.status == StudyHubStatus.loading) {
          return Scaffold(
            appBar: AppBar(title: const Text('Study')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final note = state.note;
        if (state.status == StudyHubStatus.failure || note == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Study')),
            body: Center(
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
                      onPressed: () => context.read<StudyHubCubit>().loadNote(
                        subjectId: subjectId,
                        noteId: noteId,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => sl<SummaryCubit>()..loadFromNote(note)),
            BlocProvider(create: (_) => sl<QuizCubit>()),
            BlocProvider(create: (_) => sl<FlashcardsCubit>()),
          ],
          child: DefaultTabController(
            length: 3,
            child: Scaffold(
              appBar: AppBar(
                title: Text(note.title),
                bottom: const TabBar(
                  tabs: [
                    Tab(text: 'Summary'),
                    Tab(text: 'Quiz'),
                    Tab(text: 'Flashcards'),
                  ],
                ),
              ),
              body: TabBarView(
                children: [
                  SummaryTab(note: note),
                  QuizTab(note: note),
                  FlashcardsTab(note: note),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
