import '../repositories/subjects_repository.dart';

/// Counts the notes inside a subject before confirming deletion.
class CountSubjectNotes {
  const CountSubjectNotes(this._repository);

  final SubjectsRepository _repository;

  Future<int> call(String subjectId) =>
      _repository.countSubjectNotes(subjectId);
}
