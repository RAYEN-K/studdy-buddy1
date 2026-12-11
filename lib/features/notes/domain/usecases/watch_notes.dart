import '../entities/note.dart';
import '../repositories/notes_repository.dart';

/// Streams notes for a subject ordered by last update descending.
class WatchNotes {
  const WatchNotes(this._repository);

  final NotesRepository _repository;

  Stream<List<Note>> call(String subjectId) =>
      _repository.watchNotes(subjectId);
}
