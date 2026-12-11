import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/watch_notes.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit(this._watchNotes, this._deleteNote) : super(const NotesState());

  final WatchNotes _watchNotes;
  final DeleteNote _deleteNote;

  StreamSubscription<List<Note>>? _subscription;

  void watch(String subjectId) {
    emit(state.copyWith(status: NotesStatus.loading));
    _subscription?.cancel();
    _subscription = _watchNotes(subjectId).listen(
      (notes) {
        if (isClosed) return;
        emit(NotesState(status: NotesStatus.success, notes: notes));
      },
      onError: (Object error) {
        if (isClosed) return;
        final message = error is Failure
            ? error.message
            : 'Could not load notes.';
        emit(
          state.copyWith(status: NotesStatus.failure, errorMessage: message),
        );
      },
    );
  }

  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      await _deleteNote(subjectId: subjectId, noteId: noteId);
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: NotesStatus.failure, errorMessage: f.message),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotesStatus.failure,
          errorMessage: 'Could not delete note. Try again.',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
