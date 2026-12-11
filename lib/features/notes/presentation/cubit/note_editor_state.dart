import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

enum NoteEditorStatus {
  initial,
  loading,
  ready,
  saving,
  saved,
  deleted,
  notFound,
  failure,
}

class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.note,
    this.errorMessage,
  });

  final NoteEditorStatus status;
  final Note? note;
  final String? errorMessage;

  NoteEditorState copyWith({
    NoteEditorStatus? status,
    Note? note,
    String? errorMessage,
  }) {
    return NoteEditorState(
      status: status ?? this.status,
      note: note ?? this.note,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, note, errorMessage];
}
