import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.rememberMe = false,
    this.user,
    this.failure,
  });

  final LoginStatus status;
  final bool rememberMe;
  final User? user;
  final AppFailure? failure;

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    LoginStatus? status,
    bool? rememberMe,
    User? user,
    AppFailure? failure,
  }) {
    return LoginState(
      status: status ?? this.status,
      rememberMe: rememberMe ?? this.rememberMe,
      user: user,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, rememberMe, user, failure];
}
