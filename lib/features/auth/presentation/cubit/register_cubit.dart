import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/register.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: RegisterStatus.loading));
    try {
      final user = await _register(
        displayName: displayName,
        email: email,
        password: password,
      );
      if (isClosed) return;
      emit(state.copyWith(status: RegisterStatus.success, user: user));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: RegisterStatus.failure, errorMessage: f.message),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: RegisterStatus.failure,
          errorMessage: 'Registration failed. Try again.',
        ),
      );
    }
  }
}
