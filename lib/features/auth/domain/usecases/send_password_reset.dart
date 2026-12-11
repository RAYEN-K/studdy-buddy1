import '../../../../core/error/failure.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

/// Sends a password-reset email for the given address.
class SendPasswordReset {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email}) {
    final normalizedEmail = AuthValidators.normalizeEmail(email);
    final emailError = AuthValidators.validateEmail(normalizedEmail);
    if (emailError != null) {
      throw ValidationFailure(emailError);
    }

    return _repository.sendPasswordReset(email: normalizedEmail);
  }
}
