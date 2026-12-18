import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config.dart';
import '../firebase_options.dart';

/// A sign-in problem, reduced to what the screens can explain.
enum AuthProblem { cancelled, wrongPassword, emailInUse, weakPassword, badEmail, tooMany, offline, otherMethod, unknown }

class AuthException implements Exception {
  const AuthException(this.problem, [this.detail = '']);

  final AuthProblem problem;
  final String detail;

  @override
  String toString() => 'AuthException(${problem.name}, $detail)';
}

/// Everything the app needs from Firebase Authentication. Tests use a fake.
abstract class AuthGateway {
  bool get signedIn;
  bool get emailVerified;

  /// 'password', 'google.com' or 'apple.com'.
  String get provider;

  Future<String?> token({bool refresh = false});
  Future<void> register(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> google();
  Future<void> apple();
  Future<void> sendReset(String email);
  Future<void> sendVerification();
  Future<void> reload();

  /// Firebase wants a fresh sign-in before it deletes an account.
  Future<void> confirmIdentity({String? password});
  Future<void> deleteUser();
  Future<void> signOut();
}

abstract interface class AccountIdentity {
  String? get uid;
}

abstract interface class DeletionAuthorization {
  Future<Future<void> Function()> authorizeDeletion({String? password});
}

class FirebaseGateway implements AuthGateway, AccountIdentity, DeletionAuthorization {
  @override
  String? get uid => _auth.currentUser?.uid;

  final _auth = FirebaseAuth.instance;
  bool _googleReady = false;

  @override
  bool get signedIn => _auth.currentUser != null;

  @override
  bool get emailVerified => _auth.currentUser?.emailVerified ?? false;

  @override
  String get provider {
    final providers = _auth.currentUser?.providerData.map((p) => p.providerId);
    if (providers?.contains('apple.com') == true) return 'apple.com';
    return providers?.firstOrNull ?? 'password';
  }

  @override
  Future<String?> token({bool refresh = false}) async => _auth.currentUser?.getIdToken(refresh);

  @override
  Future<void> register(String email, String password) => _run(() async {
    final result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await result.user?.sendEmailVerification();
  });

  @override
  Future<void> signIn(String email, String password) => _run(() => _auth.signInWithEmailAndPassword(email: email, password: password));

  Future<AuthCredential> _googleCredential() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      await google.initialize(clientId: defaultTargetPlatform == TargetPlatform.iOS ? DefaultFirebaseOptions.ios.iosClientId : null, serverClientId: googleWebClientId.isEmpty ? null : googleWebClientId);
      _googleReady = true;
    }
    final account = await google.authenticate();
    return GoogleAuthProvider.credential(idToken: account.authentication.idToken);
  }

  @override
  Future<void> google() => _run(() async => _auth.signInWithCredential(await _googleCredential()));

  AppleAuthProvider get _apple => AppleAuthProvider()
    ..addScope('email')
    ..addScope('name');

  @override
  Future<void> apple() => _run(() => _auth.signInWithProvider(_apple));

  @override
  Future<void> sendReset(String email) => _run(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> sendVerification() => _run(() async => _auth.currentUser?.sendEmailVerification());

  @override
  Future<void> reload() => _run(() async {
    await _auth.currentUser?.reload();
    await _auth.currentUser?.getIdToken(true);
  });

  @override
  Future<void> confirmIdentity({String? password}) async {
    await authorizeDeletion(password: password);
  }

  @override
  Future<Future<void> Function()> authorizeDeletion({String? password}) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException(AuthProblem.otherMethod);
    Future<void> Function() revoke = () async {};
    await _run(() async {
      switch (provider) {
        case 'google.com':
          await user.reauthenticateWithCredential(await _googleCredential());
          revoke = () => _run(GoogleSignIn.instance.disconnect);
        case 'apple.com':
          final result = await user.reauthenticateWithProvider(_apple);
          final code = result.additionalUserInfo?.authorizationCode;
          if (result.user?.uid != user.uid || code == null || code.isEmpty) {
            throw const AuthException(AuthProblem.otherMethod);
          }
          revoke = () => _run(() => _auth.revokeTokenWithAuthorizationCode(code));
        case 'password':
          await user.reauthenticateWithCredential(EmailAuthProvider.credential(email: user.email!, password: password ?? ''));
        default:
          throw const AuthException(AuthProblem.otherMethod);
      }
    });
    return () async {
      if (uid != user.uid) throw const AuthException(AuthProblem.otherMethod);
      await revoke();
    };
  }

  @override
  Future<void> deleteUser() => _run(() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException(AuthProblem.otherMethod);
    await user.delete();
  });

  @override
  Future<void> signOut() async {
    try {
      if (_googleReady) await GoogleSignIn.instance.signOut();
    } finally {
      await _auth.signOut();
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on GoogleSignInException catch (e) {
      throw AuthException(
        e.code == GoogleSignInExceptionCode.canceled ? AuthProblem.cancelled : AuthProblem.unknown,
        '${e.code.name} ${e.description ?? ''}',
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(switch (e.code) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' || 'user-mismatch' || 'user-disabled' => AuthProblem.wrongPassword,
        'email-already-in-use' => AuthProblem.emailInUse,
        'weak-password' => AuthProblem.weakPassword,
        'invalid-email' => AuthProblem.badEmail,
        'too-many-requests' => AuthProblem.tooMany,
        'network-request-failed' => AuthProblem.offline,
        'account-exists-with-different-credential' || 'credential-already-in-use' || 'requires-recent-login' => AuthProblem.otherMethod,
        'canceled' || 'web-context-canceled' || 'web-context-cancelled' || 'popup-closed-by-user' => AuthProblem.cancelled,
        _ => AuthProblem.unknown,
      }, e.code);
    }
  }
}
