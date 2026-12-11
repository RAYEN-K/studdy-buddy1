import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/update_display_name.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._getCurrentUser, this._updateDisplayName, this._signOut)
    : super(const ProfileState());

  final GetCurrentUser _getCurrentUser;
  final UpdateDisplayName _updateDisplayName;
  final SignOut _signOut;

  void loadProfile() {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final user = _getCurrentUser();
      emit(ProfileState(status: ProfileStatus.loaded, user: user));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ProfileStatus.failure, errorMessage: f.message),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'Could not load profile.',
        ),
      );
    }
  }

  Future<void> saveDisplayName(String displayName) async {
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      final updatedUser = await _updateDisplayName(displayName: displayName);
      if (isClosed) return;
      emit(state.copyWith(status: ProfileStatus.saved, user: updatedUser));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ProfileStatus.failure, errorMessage: f.message),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'Could not update display name. Try again.',
        ),
      );
    }
  }

  Future<void> signOut() async {
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      await _signOut();
      if (isClosed) return;
      emit(const ProfileState(status: ProfileStatus.signedOut));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: ProfileStatus.failure, errorMessage: f.message),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: 'Could not sign out. Try again.',
        ),
      );
    }
  }
}
