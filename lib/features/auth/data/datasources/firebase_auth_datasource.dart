import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Mirrors new accounts into Firebase Auth (best effort, non-fatal).
class FirebaseAuthDataSource {
  FirebaseAuthDataSource(this._auth);

  final FirebaseAuth _auth;

  Future<void> createAccount({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase account not created: ${e.code}');
    }
  }
}
