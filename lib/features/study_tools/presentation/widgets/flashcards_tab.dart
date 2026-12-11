import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/flashcards_state.dart';

class FlashcardsTab extends StatefulWidget {
  const FlashcardsTab({super.key, required this.note});

  final Note note;

  @override
  State<FlashcardsTab> createState() => _FlashcardsTabState();
}

class _FlashcardsTabState extends State<FlashcardsTab> {
  final _pageController = PageController();

  bool get _canGenerate =>
      widget.note.content.trim().length >= AiConfig.minNoteLength;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateTo(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) {
        return switch (state.status) {
          FlashcardsStatus.idle => _buildIdle(context),
          FlashcardsStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          FlashcardsStatus.failure => _buildError(context, state.errorMessage),
          FlashcardsStatus.ready => _buildDeck(context, state),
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
                  ? () => context.read<FlashcardsCubit>().generate(widget.note)
                  : null,
              child: const Text('Generate flashcards'),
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
                  ? () => context.read<FlashcardsCubit>().generate(widget.note)
                  : null,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeck(BuildContext context, FlashcardsState state) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            '${state.currentIndex + 1} / ${state.cards.length}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: state.cards.length,
              onPageChanged: (index) =>
                  context.read<FlashcardsCubit>().goToIndex(index),
              itemBuilder: (context, index) {
                final card = state.cards[index];
                final showBack = index == state.currentIndex && state.isFlipped;
                return GestureDetector(
                  onTap: () => context.read<FlashcardsCubit>().toggleFlip(),
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              showBack ? 'ANSWER' : 'QUESTION',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              showBack ? card.back : card.front,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Tap to flip',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: const Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: state.currentIndex > 0
                      ? () => _animateTo(state.currentIndex - 1)
                      : null,
                  child: const Text('Previous'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: state.currentIndex + 1 < state.cards.length
                      ? () => _animateTo(state.currentIndex + 1)
                      : null,
                  child: const Text('Next'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
