import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../validators/subject_validators.dart';

/// Renames an existing subject.
class RenameSubject {
  const RenameSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String subjectId, required String name}) {
    final normalizedName = SubjectValidators.normalizeName(name);
    final nameError = SubjectValidators.validateName(normalizedName);
    if (nameError != null) {
      throw ValidationFailure(nameError);
    }

    return _repository.renameSubject(
      subjectId: subjectId,
      name: normalizedName,
    );
  }
}
