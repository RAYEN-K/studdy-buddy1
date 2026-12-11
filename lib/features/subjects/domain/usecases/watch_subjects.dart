import '../entities/subject.dart';
import '../repositories/subjects_repository.dart';

/// Streams the current user's subjects ordered by creation time.
class WatchSubjects {
  const WatchSubjects(this._repository);

  final SubjectsRepository _repository;

  Stream<List<Subject>> call() => _repository.watchSubjects();
}
