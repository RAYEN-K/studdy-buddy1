import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

/// Updates the current user's display name.
class UpdateDisplayName {
  const UpdateDisplayName(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String displayName}) {
    final normalizedName = AuthValidators.normalizeDisplayName(displayName);
    final nameError = AuthValidators.validateDisplayName(normalizedName);
    if (nameError != null) {
      throw ValidationFailure(nameError);
    }

    return _repository.updateDisplayName(displayName: normalizedName);
  }
}
