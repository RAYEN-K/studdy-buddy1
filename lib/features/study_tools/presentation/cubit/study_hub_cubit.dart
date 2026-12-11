import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../../notes/domain/usecases/get_note.dart';
import 'study_hub_state.dart';

export 'study_hub_state.dart';

class StudyHubCubit extends Cubit<StudyHubState> {
  StudyHubCubit(this._getNote) : super(const StudyHubState());

  final GetNote _getNote;

  void setInitialNote(Note note) {
    if (isClosed) return;
    emit(StudyHubState(status: StudyHubStatus.loaded, note: note));
  }

  Future<void> loadNote({
    required String subjectId,
    required String noteId,
  }) async {
    if (isClosed) return;
    emit(state.copyWith(status: StudyHubStatus.loading, clearError: true));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: StudyHubStatus.loaded,
          note: note,
          clearError: true,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: StudyHubStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: StudyHubStatus.failure,
          errorMessage: 'Could not load note.',
        ),
      );
    }
  }
}
