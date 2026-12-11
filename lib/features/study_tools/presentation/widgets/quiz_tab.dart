import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';

class QuizTab extends StatelessWidget {
  const QuizTab({super.key, required this.note});

  final Note note;

  bool get _canGenerate => note.content.trim().length >= AiConfig.minNoteLength;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        return switch (state.status) {
          QuizStatus.idle => _buildIdle(context),
          QuizStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          QuizStatus.failure => _buildError(context, state.errorMessage),
          QuizStatus.inProgress => _buildQuestion(context, state),
          QuizStatus.completed => _buildScore(context, state),
        };
      },
    );
  }

  Widget _buildIdle(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: _canGenerate
                  ? () => context.read<QuizCubit>().generate(note)
                  : null,
              child: const Text('Generate quiz'),
            ),
            if (!_canGenerate) ...[
              const SizedBox(height: 12),
              const Text(
                'Write at least ${AiConfig.minNoteLength} characters to use AI tools',
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String? message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message ?? "AI couldn't generate this. Try again.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _canGenerate
                  ? () => context.read<QuizCubit>().generate(note)
                  : null,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context, QuizState state) {
    final question = state.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    final selected = state.selectedOptionIndex;
    final hasAnswered = state.hasAnsweredCurrent;
    final isLast = state.currentIndex + 1 == state.questions.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${state.currentIndex + 1} / ${state.questions.length}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                question.question,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < question.options.length; i++) ...[
            _QuizOptionButton(
              label: question.options[i],
              isSelected: selected == i,
              isCorrect: i == question.correctIndex,
              showResult: hasAnswered,
              onTap: hasAnswered
                  ? null
                  : () => context.read<QuizCubit>().selectAnswer(i),
            ),
            const SizedBox(height: 10),
          ],
          if (hasAnswered) ...[
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selected == question.correctIndex
                          ? 'Correct!'
                          : 'Incorrect',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(question.explanation),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<QuizCubit>().nextQuestion(),
              child: Text(isLast ? 'See score' : 'Next question'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScore(BuildContext context, QuizState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${state.score}/${state.questions.length}',
              style: Theme.of(context).textTheme.displaySmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text('Quiz complete'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.read<QuizCubit>().retrySameQuiz(),
              child: const Text('Retry same quiz'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _canGenerate
                  ? () => context.read<QuizCubit>().generate(note)
                  : null,
              child: const Text('New quiz'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizOptionButton extends StatelessWidget {
  const _QuizOptionButton({
    required this.label,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Color? backgroundColor;
    if (showResult && isCorrect) {
      backgroundColor = const Color(0xFFE6FBF3);
    } else if (showResult && isSelected && !isCorrect) {
      backgroundColor = const Color(0xFFFFDAD6);
    }

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: backgroundColor,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      child: Text(label),
    );
  }
}
