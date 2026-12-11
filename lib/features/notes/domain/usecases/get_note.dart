import '../entities/note.dart';
import '../repositories/notes_repository.dart';

/// Loads a single note by id within a subject.
class GetNote {
  const GetNote(this._repository);

  final NotesRepository _repository;

  Future<Note> call({required String subjectId, required String noteId}) {
    return _repository.getNote(subjectId: subjectId, noteId: noteId);
  }
}
