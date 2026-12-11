import 'package:equatable/equatable.dart';

import '../../../notes/domain/entities/note.dart';

enum StudyHubStatus { initial, loading, loaded, failure }

class StudyHubState extends Equatable {
  const StudyHubState({
    this.status = StudyHubStatus.initial,
    this.note,
    this.errorMessage,
  });

  final StudyHubStatus status;
  final Note? note;
  final String? errorMessage;

  StudyHubState copyWith({
    StudyHubStatus? status,
    Note? note,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StudyHubState(
      status: status ?? this.status,
      note: note ?? this.note,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, note, errorMessage];
}
