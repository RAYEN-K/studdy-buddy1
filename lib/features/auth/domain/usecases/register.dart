import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

/// Registers a new student account and creates its profile document.
class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String displayName,
    required String email,
    required String password,
  }) {
    final normalizedName = AuthValidators.normalizeDisplayName(displayName);
    final nameError = AuthValidators.validateDisplayName(normalizedName);
    if (nameError != null) {
      throw ValidationFailure(nameError);
    }

    final normalizedEmail = AuthValidators.normalizeEmail(email);
    final emailError = AuthValidators.validateEmail(normalizedEmail);
    if (emailError != null) {
      throw ValidationFailure(emailError);
    }

    final passwordError = AuthValidators.validatePassword(password);
    if (passwordError != null) {
      throw ValidationFailure(passwordError);
    }

    return _repository.register(
      displayName: normalizedName,
      email: normalizedEmail,
      password: password,
    );
  }
}
