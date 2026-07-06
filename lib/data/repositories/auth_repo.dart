import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../firestore_paths.dart';

class AuthRepo {
  AuthRepo(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await cred.user?.updateDisplayName(displayName);
    await _db.doc(FsPaths.user(cred.user!.uid)).set({
      'displayName': displayName,
      'email': email,
      'firmIds': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return cred;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();

  /// The user profile doc (firm list, default firm).
  Stream<Map<String, dynamic>?> watchProfile(String uid) =>
      _db.doc(FsPaths.user(uid)).snapshots().map(
          (snap) => snap.exists ? snap.data()! : null);

  Future<void> setDefaultFirm(String uid, String firmId) =>
      _db.doc(FsPaths.user(uid)).set(
        {'defaultFirmId': firmId},
        SetOptions(merge: true),
      );
}
