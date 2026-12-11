import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/summary_state.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.note});

  final Note note;

  bool get _canGenerate => note.content.trim().length >= AiConfig.minNoteLength;

  String _formatDate(DateTime? dateTime) {
    if (dateTime == null) return 'Just now';
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    return '${dateTime.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) {
        if (state.status == SummaryStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == SummaryStatus.failure) {
          return _SummaryErrorView(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            canGenerate: _canGenerate,
            onRetry: () => context.read<SummaryCubit>().generate(note),
          );
        }

        if (state.status == SummaryStatus.success && state.summary != null) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.isNoteOutdated)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Your note changed since this summary',
                      style: TextStyle(color: Color(0xFF92400E)),
                    ),
                  ),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      state.summary!,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Generated ${_formatDate(state.summaryUpdatedAt)}',
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: const Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: _canGenerate
                      ? () => context.read<SummaryCubit>().generate(note)
                      : null,
                  child: const Text('Regenerate'),
                ),
                if (!_canGenerate) ...[
                  const SizedBox(height: 8),
                  const _ShortNoteHint(),
                ],
              ],
            ),
          );
        }

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton(
                  onPressed: _canGenerate
                      ? () => context.read<SummaryCubit>().generate(note)
                      : null,
                  child: const Text('Generate summary'),
                ),
                if (!_canGenerate) ...[
                  const SizedBox(height: 12),
                  const _ShortNoteHint(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryErrorView extends StatelessWidget {
  const _SummaryErrorView({
    required this.message,
    required this.canGenerate,
    required this.onRetry,
  });

  final String message;
  final bool canGenerate;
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
            FilledButton(
              onPressed: canGenerate ? onRetry : null,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortNoteHint extends StatelessWidget {
  const _ShortNoteHint();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Write at least ${AiConfig.minNoteLength} characters to use AI tools',
      textAlign: TextAlign.center,
    );
  }
}
