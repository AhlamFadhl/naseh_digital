import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/core/network/app_config.dart';
import 'package:naseh_digital/core/result/result.dart';
import 'package:naseh_digital/features/auth/domain/entities/auth_credentials.dart';
import 'package:naseh_digital/features/auth/domain/strategies/auth_credential_strategy.dart';

/// Obtains credentials through Google Sign-In.
class GoogleAuthStrategy implements AuthCredentialStrategy {
  GoogleAuthStrategy(this._config);

  static const String _failureMessage = 'لم يتم الدخول بحساب جوجل';

  final AppConfig _config;
  bool _initialized = false;

  @override
  Future<Result<LoginCredentials>> acquireCredentials() async {
    final account = await acquireGoogleAccount();
    return switch (account) {
      Success(:final data) => Success(
          LoginCredentials(email: data.email, provider: googleProvider),
        ),
      FailureResult(:final failure) => FailureResult(failure),
    };
  }

  Future<Result<GoogleAccountData>> acquireGoogleAccount() async {
    try {
      await _ensureInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      return Success(
        GoogleAccountData(
          email: account.email,
          displayName: account.displayName ?? '',
        ),
      );
    } catch (e) {
      debugPrint('Google sign-in failed: $e');
      return const FailureResult(UnknownFailure(_failureMessage));
    }
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(
      clientId: _config.googleClientId,
      serverClientId: _config.googleServerClientId,
    );
    _initialized = true;
  }
}
