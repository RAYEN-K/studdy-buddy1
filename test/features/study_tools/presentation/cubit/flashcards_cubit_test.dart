import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy_ai/core/error/failure.dart';
import 'package:studybuddy_ai/features/notes/domain/entities/note.dart';
import 'package:studybuddy_ai/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy_ai/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy_ai/features/study_tools/presentation/cubit/flashcards_state.dart';

class MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

void main() {
  late MockGenerateFlashcards generateFlashcards;

  final note = Note(
    id: 'note-1',
    subjectId: 'sub-1',
    title: 'TCP/IP',
    content: 'a' * 200,
  );
  final cards = List.generate(
    8,
    (i) => Flashcard(front: 'Front $i', back: 'Back $i'),
  );

  setUp(() {
    generateFlashcards = MockGenerateFlashcards();
  });

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, ready] and toggleFlip flips current card',
    build: () {
      when(() => generateFlashcards(note)).thenAnswer((_) async => cards);
      return FlashcardsCubit(generateFlashcards);
    },
    act: (cubit) async {
      await cubit.generate(note);
      cubit.toggleFlip();
      cubit.goToIndex(1);
    },
    expect: () => [
      const FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(status: FlashcardsStatus.ready, cards: cards),
      FlashcardsState(
        status: FlashcardsStatus.ready,
        cards: cards,
        isFlipped: true,
      ),
      FlashcardsState(
        status: FlashcardsStatus.ready,
        cards: cards,
        currentIndex: 1,
        isFlipped: false,
      ),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'generate emits [loading, failure] on AiFailure',
    build: () {
      when(() => generateFlashcards(note))
          .thenThrow(const AiFailure("AI couldn't generate this. Try again."));
      return FlashcardsCubit(generateFlashcards);
    },
    act: (cubit) => cubit.generate(note),
    expect: () => const [
      FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(
        status: FlashcardsStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );
}
