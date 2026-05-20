import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AppAuthUser {
  const AppAuthUser({
    required this.uid,
    this.displayName,
    this.email,
    this.photoUrl,
  });

  factory AppAuthUser.fromFirebaseUser(User user) {
    return AppAuthUser(
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      photoUrl: user.photoURL,
    );
  }

  final String uid;
  final String? displayName;
  final String? email;
  final String? photoUrl;

  String get label => displayName?.trim().isNotEmpty == true
      ? displayName!.trim()
      : email ?? 'Google user';
}

abstract class AppAuthService {
  Stream<AppAuthUser?> get authStateChanges;

  Future<void> signInWithGoogle();

  Future<void> signOut();
}

class DisabledAuthService implements AppAuthService {
  const DisabledAuthService();

  @override
  Stream<AppAuthUser?> get authStateChanges => Stream<AppAuthUser?>.value(null);

  @override
  Future<void> signInWithGoogle() async {
    throw const AuthException(
      'Firebase config is not ready. Run flutterfire configure first.',
    );
  }

  @override
  Future<void> signOut() async {}
}

class FirebaseGoogleAuthService implements AppAuthService {
  FirebaseGoogleAuthService({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  Future<void>? _googleSignInInitialization;
  bool _googleSignInInitialized = false;

  @override
  Stream<AppAuthUser?> get authStateChanges => _firebaseAuth
      .authStateChanges()
      .map((user) => user == null ? null : AppAuthUser.fromFirebaseUser(user));

  @override
  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      await _firebaseAuth.signInWithPopup(GoogleAuthProvider());
      return;
    }

    await _initializeGoogleSignIn();
    if (!_googleSignIn.supportsAuthenticate()) {
      throw const AuthException(
        'Google sign-in is not supported on this platform.',
      );
    }

    try {
      final googleUser = await _googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw const AuthException('Google sign-in did not return an ID token.');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      await _firebaseAuth.signInWithCredential(credential);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthSignInCanceledException();
      }
      throw AuthException(error.description ?? 'Google sign-in failed.');
    }
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    if (!kIsWeb && _googleSignInInitialized) {
      await _googleSignIn.signOut();
    }
  }

  Future<void> _initializeGoogleSignIn() {
    final existingInitialization = _googleSignInInitialization;
    if (existingInitialization != null) {
      return existingInitialization;
    }

    final initialization = _googleSignIn.initialize().then((_) {
      _googleSignInInitialized = true;
    });
    _googleSignInInitialization = initialization;
    return initialization;
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthSignInCanceledException extends AuthException {
  const AuthSignInCanceledException() : super('Google sign-in was canceled.');
}
