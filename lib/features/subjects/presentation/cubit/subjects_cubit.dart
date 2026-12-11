import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/subject.dart';
import '../../domain/usecases/count_subject_notes.dart';
import '../../domain/usecases/create_subject.dart';
import '../../domain/usecases/delete_subject.dart';
import '../../domain/usecases/rename_subject.dart';
import '../../domain/usecases/watch_subjects.dart';
import 'subjects_state.dart';

class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit(
    this._watchSubjects,
    this._createSubject,
    this._renameSubject,
    this._countSubjectNotes,
    this._deleteSubject,
  ) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final CountSubjectNotes _countSubjectNotes;
  final DeleteSubject _deleteSubject;

  StreamSubscription<List<Subject>>? _subscription;

  void watch() {
    emit(state.copyWith(status: SubjectsStatus.loading));
    _subscription?.cancel();
    _subscription = _watchSubjects().listen(
      (subjects) {
        if (isClosed) return;
        emit(SubjectsState(status: SubjectsStatus.success, subjects: subjects));
      },
      onError: (Object error) {
        if (isClosed) return;
        final message = error is Failure
            ? error.message
            : 'Could not load subjects.';
        emit(
          state.copyWith(status: SubjectsStatus.failure, errorMessage: message),
        );
      },
    );
  }

  Future<bool> createSubject({
    required String name,
    required int colorValue,
  }) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _createSubject(name: name, colorValue: colorValue);
      if (isClosed) return false;
      emit(state.copyWith(status: SubjectsStatus.success, isSubmitting: false));
      return true;
    } on Failure catch (f) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: SubjectsStatus.failure,
          isSubmitting: false,
          errorMessage: f.message,
        ),
      );
      return false;
    } on Object {
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: SubjectsStatus.failure,
          isSubmitting: false,
          errorMessage: 'Could not create subject. Try again.',
        ),
      );
      return false;
    }
  }

  Future<bool> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _renameSubject(subjectId: subjectId, name: name);
      if (isClosed) return false;
      emit(state.copyWith(status: SubjectsStatus.success, isSubmitting: false));
      return true;
    } on Failure catch (f) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: SubjectsStatus.failure,
          isSubmitting: false,
          errorMessage: f.message,
        ),
      );
      return false;
    } on Object {
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: SubjectsStatus.failure,
          isSubmitting: false,
          errorMessage: 'Could not rename subject. Try again.',
        ),
      );
      return false;
    }
  }

  Future<int?> countNotes(String subjectId) async {
    try {
      return await _countSubjectNotes(subjectId);
    } on Failure catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SubjectsStatus.failure,
            errorMessage: f.message,
          ),
        );
      }
      return null;
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: SubjectsStatus.failure,
            errorMessage: 'Could not count notes. Try again.',
          ),
        );
      }
      return null;
    }
  }

  Future<bool> deleteSubject(String subjectId) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _deleteSubject(subjectId);
      if (isClosed) return false;
      emit(state.copyWith(status: SubjectsStatus.success, isSubmitting: false));
      return true;
    } on Failure catch (f) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: SubjectsStatus.failure,
          isSubmitting: false,
          errorMessage: f.message,
        ),
      );
      return false;
    } on Object {
      if (isClosed) return false;
      emit(
        state.copyWith(
          status: SubjectsStatus.failure,
          isSubmitting: false,
          errorMessage: 'Could not delete subject. Try again.',
        ),
      );
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
