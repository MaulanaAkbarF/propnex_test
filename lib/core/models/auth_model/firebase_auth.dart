import 'package:firebase_auth/firebase_auth.dart';

class GoogleAuthResult {
  GoogleAuthResult({
    required this.googleUserId,
    required this.email,
    required this.idToken,
    required this.firebaseUserCredential,
    this.displayName,
    this.photoUrl,
  });

  final String googleUserId;
  final String email;
  final String idToken;
  final String? displayName;
  final String? photoUrl;
  final UserCredential? firebaseUserCredential;

  Map<String, dynamic> toBackendPayload() => {
    "google_user_id": googleUserId,
    "email": email,
    "display_name": displayName,
    "photo_url": photoUrl,
    "id_token": idToken,
  };
}

class AppleAuthResult {
  final String? appleUserIdentifier;
  final String? email;
  final String? givenName;
  final String? familyName;
  final String identityToken;
  final String authorizationCode;
  final String rawNonce;
  final UserCredential? firebaseUserCredential;

  const AppleAuthResult({
    required this.appleUserIdentifier,
    required this.email,
    required this.givenName,
    required this.familyName,
    required this.identityToken,
    required this.authorizationCode,
    required this.rawNonce,
    required this.firebaseUserCredential,
  });

  String? get firebaseUid => firebaseUserCredential?.user?.uid;

  Map<String, dynamic> toBackendPayload() {
    return {
      'provider': 'apple.com',
      'appleUserIdentifier': appleUserIdentifier,
      'email': email,
      'givenName': givenName,
      'familyName': familyName,
      'identityToken': identityToken,
      'authorizationCode': authorizationCode,
      'firebaseUid': firebaseUid,
    };
  }
}