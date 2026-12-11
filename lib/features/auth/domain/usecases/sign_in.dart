import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

/// Signs in an existing student with email and password.
class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String password}) {
    final normalizedEmail = AuthValidators.normalizeEmail(email);
    final emailError = AuthValidators.validateEmail(normalizedEmail);
    if (emailError != null) {
      throw ValidationFailure(emailError);
    }

    final passwordError = AuthValidators.validateSignInPassword(password);
    if (passwordError != null) {
      throw ValidationFailure(passwordError);
    }

    return _repository.signIn(email: normalizedEmail, password: password);
  }
}
