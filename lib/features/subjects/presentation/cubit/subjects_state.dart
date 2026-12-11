import 'package:equatable/equatable.dart';

import '../../domain/entities/subject.dart';

enum SubjectsStatus { initial, loading, success, failure }

class SubjectsState extends Equatable {
  const SubjectsState({
    this.status = SubjectsStatus.initial,
    this.subjects = const [],
    this.isSubmitting = false,
    this.errorMessage,
  });

  final SubjectsStatus status;
  final List<Subject> subjects;
  final bool isSubmitting;
  final String? errorMessage;

  SubjectsState copyWith({
    SubjectsStatus? status,
    List<Subject>? subjects,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return SubjectsState(
      status: status ?? this.status,
      subjects: subjects ?? this.subjects,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, subjects, isSubmitting, errorMessage];
}
