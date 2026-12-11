import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_flashcards.dart';
import 'flashcards_state.dart';

class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit(this._generateFlashcards) : super(const FlashcardsState());

  final GenerateFlashcards _generateFlashcards;

  Future<void> generate(Note note) async {
    emit(const FlashcardsState(status: FlashcardsStatus.loading));
    try {
      final cards = await _generateFlashcards(note);
      if (isClosed) return;
      emit(FlashcardsState(status: FlashcardsStatus.ready, cards: cards));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: f.message,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        const FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );
    }
  }

  void toggleFlip() {
    if (state.status != FlashcardsStatus.ready) return;
    emit(state.copyWith(isFlipped: !state.isFlipped));
  }

  void goToIndex(int index) {
    if (index < 0 || index >= state.cards.length) return;
    emit(state.copyWith(currentIndex: index, isFlipped: false));
  }
}
