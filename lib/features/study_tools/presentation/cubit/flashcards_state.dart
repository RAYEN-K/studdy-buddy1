import 'package:equatable/equatable.dart';

import '../../domain/entities/flashcard.dart';

enum FlashcardsStatus { idle, loading, ready, failure }

class FlashcardsState extends Equatable {
  const FlashcardsState({
    this.status = FlashcardsStatus.idle,
    this.cards = const [],
    this.currentIndex = 0,
    this.isFlipped = false,
    this.errorMessage,
  });

  final FlashcardsStatus status;
  final List<Flashcard> cards;
  final int currentIndex;
  final bool isFlipped;
  final String? errorMessage;

  FlashcardsState copyWith({
    FlashcardsStatus? status,
    List<Flashcard>? cards,
    int? currentIndex,
    bool? isFlipped,
    String? errorMessage,
  }) {
    return FlashcardsState(
      status: status ?? this.status,
      cards: cards ?? this.cards,
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    cards,
    currentIndex,
    isFlipped,
    errorMessage,
  ];
}
