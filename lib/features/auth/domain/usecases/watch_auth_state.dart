import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Streams the current authentication state.
class WatchAuthState {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.authStateChanges();
}
