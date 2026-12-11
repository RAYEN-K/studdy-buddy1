import '../../../../core/error/failure.dart';
import '../constants/subject_palette.dart';
import '../repositories/subjects_repository.dart';
import '../validators/subject_validators.dart';

/// Creates a subject with a validated name and palette color.
class CreateSubject {
  const CreateSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String name, required int colorValue}) {
    final normalizedName = SubjectValidators.normalizeName(name);
    final nameError = SubjectValidators.validateName(normalizedName);
    if (nameError != null) {
      throw ValidationFailure(nameError);
    }

    if (!SubjectPalette.colors.contains(colorValue)) {
      throw const ValidationFailure('Select a valid subject color');
    }

    return _repository.createSubject(
      name: normalizedName,
      colorValue: colorValue,
    );
  }
}
