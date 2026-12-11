import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/create_note.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/get_note.dart';
import '../../domain/usecases/update_note.dart';
import 'note_editor_state.dart';

class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit(
    this._getNote,
    this._createNote,
    this._updateNote,
    this._deleteNote,
  ) : super(const NoteEditorState());

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;

  Future<void> loadNote({required String subjectId, String? noteId}) async {
    if (noteId == null) {
      emit(const NoteEditorState(status: NoteEditorStatus.ready));
      return;
    }

    emit(const NoteEditorState(status: NoteEditorStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(NoteEditorState(status: NoteEditorStatus.ready, note: note));
    } on NotFoundFailure catch (f) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: f.message,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: f.message,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        const NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'Could not load note.',
        ),
      );
    }
  }

  Future<void> saveNote({
    required String subjectId,
    String? noteId,
    required String title,
    required String content,
  }) async {
    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      if (noteId == null) {
        await _createNote(subjectId: subjectId, title: title, content: content);
      } else {
        await _updateNote(
          subjectId: subjectId,
          noteId: noteId,
          title: title,
          content: content,
        );
      }
      if (isClosed) return;
      emit(state.copyWith(status: NoteEditorStatus.saved));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: f.message,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: 'Could not save note. Try again.',
        ),
      );
    }
  }

  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      await _deleteNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(state.copyWith(status: NoteEditorStatus.deleted));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: f.message,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: 'Could not delete note. Try again.',
        ),
      );
    }
  }
}
