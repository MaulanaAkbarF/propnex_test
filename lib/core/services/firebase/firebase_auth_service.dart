import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../models/auth_model/firebase_auth.dart';

class FirebaseGoogleAuthService {
  FirebaseGoogleAuthService({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance, _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  static bool _initialized = false;

  Future<GoogleAuthResult> signInWithGoogle() async {
    if (!_initialized) {
      await _googleSignIn.initialize();
      _initialized = true;
    }

    final googleAccount = await _googleSignIn.authenticate();
    final googleAuthentication = googleAccount.authentication;
    final idToken = googleAuthentication.idToken;
    if (idToken == null || idToken.isEmpty) throw Exception('Google ID token tidak ditemukan.');

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final firebaseCredential = await _firebaseAuth.signInWithCredential(credential);

    return GoogleAuthResult(
      googleUserId: googleAccount.id,
      email: googleAccount.email,
      displayName: googleAccount.displayName,
      photoUrl: googleAccount.photoUrl,
      idToken: idToken,
      firebaseUserCredential: firebaseCredential,
    );
  }
}

class FirebaseAppleAuthService {
  FirebaseAppleAuthService({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;
  final FirebaseAuth _firebaseAuth;

  Future<AppleAuthResult> signInWithApple() async {
    final rawNonce = _generateNonce();
    final hashedNonce = _sha256ofString(rawNonce);

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    final identityToken = appleCredential.identityToken;
    if (identityToken == null || identityToken.isEmpty) throw Exception('Apple identity token tidak ditemukan.');

    final oauthCredential = AppleAuthProvider.credentialWithIDToken(
      identityToken,
      rawNonce,
      AppleFullPersonName(
        givenName: appleCredential.givenName,
        familyName: appleCredential.familyName,
      ),
    );

    final firebaseCredential = await _firebaseAuth.signInWithCredential(oauthCredential);
    return AppleAuthResult(
      appleUserIdentifier: appleCredential.userIdentifier,
      email: appleCredential.email,
      givenName: appleCredential.givenName,
      familyName: appleCredential.familyName,
      identityToken: identityToken,
      authorizationCode: appleCredential.authorizationCode,
      rawNonce: rawNonce,
      firebaseUserCredential: firebaseCredential,
    );
  }

  String _generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    return List.generate(length, (_) => charset[Random.secure().nextInt(charset.length)]).join();
  }

  String _sha256ofString(String input) => sha256.convert(utf8.encode(input)).toString();
}
