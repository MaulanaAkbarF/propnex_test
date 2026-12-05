import 'dart:io';

import '../../../../constant_values/constant_enum.dart';
import '../../../../global_values/global_data.dart';
import '../../../../models/auth_model/model_data_user.dart';
import '../../global_url.dart';
import '../../http_connection.dart';

class AuthServiceHttp extends HttpConnection {
  AuthServiceHttp(super.context);

  Future<bool> registerFcmToken() async {
    if (GlobalData.fcmToken == '') return false;
    ApiResponse? resp = await dioRequest(DioMethod.patch, "${ApiService.getEndpoint()}/profile/fcm-token", body: {
      "fcm_token": GlobalData.fcmToken
    });
    if ((resp != null) && resp.success) return true;
    return false;
  }

  Future<bool> requestOtp(String phoneNumber) async {
    if (phoneNumber == '') return false;
    ApiResponse? resp = await dioRequest(DioMethod.post, "${ApiService.getEndpoint()}/auth/request", headers: {"Idempotency-Key": GlobalData.idempotencyKeyLogin}, body: {
      // 'user_type': 'member',
      "phone_number": phoneNumber,
    });
    if ((resp != null) && resp.success) return true;
    return false;
  }

  Future<UserAuth?> verifyOtp(String phoneNumber, String otpCode) async {
    if (otpCode == '') return null;
    ApiResponse? resp = await dioRequest(DioMethod.post, "${ApiService.getEndpoint()}/auth/verify", body: {
      // 'user_type': 'member',
      "phone_number": phoneNumber,
      "otp_code": otpCode,
    });
    if ((resp != null) && resp.success) return UserAuth.fromJson(resp.data);
    return null;
  }

  Future<UserAuth?> googleLogin(String idToken, {String? email}) async {
    ApiResponse? resp = await dioRequest(DioMethod.post, "${ApiService.getEndpoint()}/auth/google", headers: {"Idempotency-Key": GlobalData.idempotencyKeyLogin}, body: {
      "id_token": idToken,
      "device_type": Platform.isAndroid ? "android" : "ios",
      "email": ?email,
    });
    if ((resp != null) && resp.success) return UserAuth.fromJson(resp.data);
    return null;
  }

  Future<UserAuth?> appleLogin(
    String authorizationCode,
    String identityToken,
  ) async {
    ApiResponse? resp = await dioRequest(DioMethod.post, "${ApiService.getEndpoint()}/auth/apple", headers: {"Idempotency-Key": GlobalData.idempotencyKeyLogin}, body: {
      "authorization_code": authorizationCode,
      "identity_token": identityToken,
    });
    if ((resp != null) && resp.success) return UserAuth.fromJson(resp.data);
    return null;
  }

  Future<bool> logout() async {
    ApiResponse? resp = await dioRequest(DioMethod.post, "${ApiService.getEndpoint()}/auth/logout");
    if ((resp != null) && resp.success) return true;
    return false;
  }
}
