import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  static Future<void> loginUser(String email, String password) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthenticationException(
          message: error.message ?? 'Authentication error.');
    }
  }

  static Future<void> signupUser(
    String email,
    String password,
    String enteredUsername,
  ) async {
    try {
      final userCredentials =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await userCredentials.user!.updateDisplayName(enteredUsername);
    } on FirebaseAuthException catch (error) {
      throw AuthenticationException(
          message: error.message ?? 'Authentication error.');
    }
  }

  static Future<void> anonymousLogin() async {
    try {
      await _firebaseAuth.signInAnonymously();
    } on FirebaseAuthException catch (error) {
      throw AuthenticationException(
          message: error.message ?? 'Authentication error.');
    }
  }
}

class AuthenticationException implements Exception {
  final String? message;

  const AuthenticationException({this.message});
}
