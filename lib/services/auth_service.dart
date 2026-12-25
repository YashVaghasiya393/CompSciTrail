import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<AppUser> fetchProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) {
      throw const AuthException('Account profile not found. Contact an admin.');
    }
    final user = AppUser.fromMap(uid, doc.data()!);
    if (!user.isActive) {
      await _auth.signOut();
      throw const AuthException('This account has been disabled.');
    }
    return user;
  }

  Future<AppUser> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await fetchProfile(cred.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapError(e.code));
    } on FirebaseException {
      throw const AuthException('Network error. Check your connection.');
    }
  }

  /// Public registration creates Teacher accounts ONLY.
  Future<AppUser> registerTeacher({
    required String displayName,
    required String email,
    required String password,
    required String region,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      await _db.collection('users').doc(uid).set({
        'displayName': displayName.trim(),
        'email': email.trim(),
        'role': 'teacher',
        'status': 'active',
        'region': region,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return await fetchProfile(uid);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapError(e.code));
    } on FirebaseException {
      throw const AuthException('Could not save profile. Check your connection.');
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapError(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _mapError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Authentication failed. Try again.';
    }
  }
}