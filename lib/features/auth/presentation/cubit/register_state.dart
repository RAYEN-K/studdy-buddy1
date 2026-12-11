import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

enum RegisterStatus { initial, loading, success, failure }

class RegisterState extends Equatable {
  const RegisterState({
    this.status = RegisterStatus.initial,
    this.user,
    this.errorMessage,
  });

  final RegisterStatus status;
  final AppUser? user;
  final String? errorMessage;

  RegisterState copyWith({
    RegisterStatus? status,
    AppUser? user,
    String? errorMessage,
  }) {
    return RegisterState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}
