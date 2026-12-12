import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/repositories/auth_repository.dart';

/// Sign-in state the auth screens listen to through Provider. Each action
/// returns null on success or a message to show the player.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repo);

  final AuthRepository _repo;

  /// True while a Firebase call runs; the screens disable their buttons.
  bool busy = false;

  bool get isSignedIn => _repo.currentUser != null;

  /// The nickname given at sign-up; guests have none.
  String get nickname => _repo.currentUser?.displayName ?? 'Guest';

  Future<String?> signIn(String email, String password) =>
      _run(() => _repo.signIn(email: email.trim(), password: password));

  Future<String?> signUp(String nickname, String email, String password) =>
      _run(
        () => _repo.signUp(
          nickname: nickname.trim(),
          email: email.trim(),
          password: password,
        ),
      );

  Future<String?> signInAsGuest() => _run(_repo.signInAsGuest);

  Future<String?> sendPasswordReset(String email) =>
      _run(() => _repo.sendPasswordReset(email.trim()));

  Future<void> signOut() => _repo.signOut();

  Future<String?> _run(Future<void> Function() action) async {
    busy = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on FirebaseAuthException catch (e) {
      return authMessage(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

/// Turns a Firebase Auth error code into a message a player understands.
String authMessage(FirebaseAuthException e) => switch (e.code) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => 'Wrong email or password.',
  'email-already-in-use' => 'That email is already registered.',
  'invalid-email' => "That email address isn't valid.",
  'weak-password' => 'Password is too weak. Use at least 6 characters.',
  'user-disabled' => 'This account has been disabled.',
  'too-many-requests' => 'Too many attempts. Try again in a few minutes.',
  'network-request-failed' => 'No internet connection. Check it and retry.',
  'operation-not-allowed' => "This sign-in method isn't turned on.",
  _ => e.message ?? 'Something went wrong. Please try again.',
};
