import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/data/strategies/google_auth_strategy.dart';
import 'package:naseh_digital/features/auth/data/strategies/platform_auth_strategy.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/auth/domain/strategies/auth_credential_strategy.dart';
import 'package:naseh_digital/features/auth/domain/usecases/login_with_strategy_usecase.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    required LoginWithStrategyUseCase loginWithStrategy,
    required GoogleAuthStrategy googleStrategy,
  })  : _loginWithStrategy = loginWithStrategy,
        _googleStrategy = googleStrategy,
        super(const LoginState());

  final LoginWithStrategyUseCase _loginWithStrategy;
  final GoogleAuthStrategy _googleStrategy;

  void toggleRememberMe(bool value) {
    emit(state.copyWith(rememberMe: value));
  }

  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) {
    final strategy = PlatformAuthStrategy(email: email, password: password);
    return _login(strategy, rememberMe: state.rememberMe);
  }

  Future<void> loginWithGoogle() {
    return _login(_googleStrategy, rememberMe: true);
  }

  Future<void> _login(
    AuthCredentialStrategy strategy, {
    required bool rememberMe,
  }) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: LoginStatus.loading));
    final result = await _loginWithStrategy(strategy, rememberMe: rememberMe);
    emit(_stateFromResult(result));
  }

  LoginState _stateFromResult(Result<User> result) {
    return result.fold(
      onSuccess: (user) =>
          state.copyWith(status: LoginStatus.success, user: user),
      onFailure: (failure) =>
          state.copyWith(status: LoginStatus.failure, failure: failure),
    );
  }
}
