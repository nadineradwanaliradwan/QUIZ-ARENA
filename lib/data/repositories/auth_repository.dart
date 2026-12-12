import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Firebase Authentication plus the player's profile in Firestore `players`.
/// Firebase is read lazily, so a fake can implement this class in tests
/// without initialising Firebase.
class AuthRepository {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Future<void> signIn({required String email, required String password}) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  /// Creates the account, then the `players/<uid>` profile document.
  Future<void> signUp({
    required String nickname,
    required String email,
    required String password,
  }) async {
    final user = (await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    )).user!;
    await user.updateDisplayName(nickname);
    // Not awaited: Firestore keeps the write and sends it when it can, so
    // sign-up doesn't hang offline.
    FirebaseFirestore.instance
        .collection('players')
        .doc(user.uid)
        .set({
          'nickname': nickname,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        })
        .catchError((Object e) => debugPrint('Profile not saved: $e'));
  }

  Future<void> signInAsGuest() => _auth.signInAnonymously();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();
}
