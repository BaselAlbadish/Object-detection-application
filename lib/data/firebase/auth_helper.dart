import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';

class AuthHelper {
  AuthHelper._();

  static AuthHelper authHelper = AuthHelper._();
  FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  bool success = false;

  Future<UserCredential> createNewAccount(String email, String password) {
    return firebaseAuth.createUserWithEmailAndPassword(
        email: email, password: password);
  }

  Future<void> signIn(String email, String password) async {
    success = false;
    try {
      await firebaseAuth.signInWithEmailAndPassword(
          email: email, password: password);
      success = true;
    } on FirebaseAuthException catch (e) {
      log('Sign in failed: ${e.code}');
    }
  }

  logout() async {
    await firebaseAuth.signOut();
  }

  forgetPassword(String email) async {
    firebaseAuth.sendPasswordResetEmail(email: email);
  }

  verifyEmail() async {
    firebaseAuth.currentUser!.sendEmailVerification();
  }
}
