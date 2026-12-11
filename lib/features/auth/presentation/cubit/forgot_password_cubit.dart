import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/send_password_reset.dart';
import 'forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._sendPasswordReset)
    : super(const ForgotPasswordState());

  final SendPasswordReset _sendPasswordReset;

  Future<void> sendReset({required String email}) async {
    emit(state.copyWith(status: ForgotPasswordStatus.loading));
    try {
      await _sendPasswordReset(email: email);
      if (isClosed) return;
      emit(state.copyWith(status: ForgotPasswordStatus.sent));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          errorMessage: f.message,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          errorMessage: 'Could not send reset email. Try again.',
        ),
      );
    }
  }
}
