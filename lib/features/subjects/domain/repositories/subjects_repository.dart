import '../entities/subject.dart';

/// Contract for subject CRUD and note-count queries.
abstract interface class SubjectsRepository {
  Stream<List<Subject>> watchSubjects();

  Future<void> createSubject({required String name, required int colorValue});

  Future<void> renameSubject({required String subjectId, required String name});

  Future<int> countSubjectNotes(String subjectId);

  Future<void> deleteSubject(String subjectId);
}
