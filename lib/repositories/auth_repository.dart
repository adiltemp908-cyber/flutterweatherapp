import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthSession {
  const AuthSession({required this.uid, required this.email});

  final String uid;
  final String email;
}

class AuthRepository {
  AuthRepository({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth;

  final FirebaseAuth? _firebaseAuth;

  FirebaseAuth get _auth {
    final instance = _firebaseAuth;
    if (instance != null) return instance;

    if (Firebase.apps.isEmpty) {
      throw const AuthException(
        'Firebase is not configured yet. Run "flutterfire configure" and restart the app.',
      );
    }
    return FirebaseAuth.instance;
  }

  String? get currentUserEmail {
    if (_firebaseAuth == null && Firebase.apps.isEmpty) {
      return null;
    }
    return _auth.currentUser?.email;
  }

  String? get currentUserId {
    if (_firebaseAuth == null && Firebase.apps.isEmpty) {
      return null;
    }
    return _auth.currentUser?.uid;
  }

  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Authentication failed. Please try again.');
      }
      return AuthSession(uid: user.uid, email: user.email ?? email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    }
  }

  Future<AuthSession> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Authentication failed. Please try again.');
      }
      return AuthSession(uid: user.uid, email: user.email ?? email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    }
  }

  Future<void> signOut() async {
    if (_firebaseAuth == null && Firebase.apps.isEmpty) {
      return;
    }
    await _auth.signOut();
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    return switch (e.code) {
      'invalid-email' => 'Enter a valid email address.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Incorrect email or password.',
      'email-already-in-use' => 'An account already exists for that email.',
      'weak-password' => 'Password must be at least 6 characters.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      'operation-not-allowed' =>
        'Email/password sign-in is not enabled in Firebase Console.',
      'network-request-failed' => 'Network error. Check your connection.',
      _ => e.message ?? 'Authentication failed. Please try again.',
    };
  }
}
