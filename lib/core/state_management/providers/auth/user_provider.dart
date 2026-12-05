import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../ui/_components/modal_bottom_sheet/regular_bottom_sheet.dart';
import '../../../../ui/page_auth/login_screen.dart';
import '../../../../ui/page_main/_global_pages/main_navbar_screen.dart';
import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../global_values/global_data.dart';
import '../../../local_storages/shared_preferences/user/shared_saved_users.dart';
import '../../../local_storages/shared_preferences/user/shared_user.dart';
import '../../../models/auth_model/model_data_user.dart';
import '../../../services/firebase/firebase_auth_service.dart';
import '../../../services/http_services/endpoints/auth/auth_services.dart';
import '../../../utilities/extensions/primitive_data/string_ext.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/input_func.dart';
import '../../../utilities/functions/logger_func.dart';
import '../../../utilities/functions/page_routes_func.dart';
import '../../../utilities/functions/system_func.dart';
import '../_utilities/main_navbar_provider.dart';
import '../_utilities/navigator_provider.dart';

class UserProvider extends ChangeNotifier {
  UserAuth? _auth;
  String _phoneNumber = '';
  bool _isGuestMode = false;

  UserAuth? get auth => _auth;
  User? get user => _auth?.user;
  String get phoneNumber => _phoneNumber;
  bool get isGuestMode => _isGuestMode;

  Future<bool> signInWithGuestMode(BuildContext context) async {
    try {
      _isGuestMode = true;
      await SharedPrefUsers.saveInitialUser();
      notifyListeners();
      if (!context.mounted) return false;
      startScreenRemoveAll(context, const MainNavbarScreen());
      return true;
    } catch (e, s) {
      clog('Terjadi masalah saat masuk sebagai tamu: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  Future<bool> signInWithGoogle(BuildContext context) async {
    try {
      GlobalData.idempotencyKeyLogin = generateRandomString(30);
      final credentials = await FirebaseGoogleAuthService().signInWithGoogle();
      if (!context.mounted) return false;
      // final auth = await AuthServiceHttp(context).googleLogin(credentials.idToken, email: credentials.email);
      // if (auth == null) throw Exception('Backend menolak login Google.');
      final auth = UserAuth(user: User(id: 1, uuid: credentials.idToken, email: credentials.email, name: credentials.displayName, avatarUrl: credentials.photoUrl));
      _isGuestMode = false;
      await setAuth(auth, context: context);
      await SharedPrefUsers.saveInitialUser();
      if (!context.mounted) return false;
      startScreenRemoveAll(context, const MainNavbarScreen());
      return true;
    } catch (e, s) {
      clog('Terjadi masalah saat login Google: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      if (context.mounted) showSnackBar(context, context.tr('auth.google_failed'));
      return false;
    }
  }

  Future<bool> signInWithApple(BuildContext context) async {
    try {
      GlobalData.idempotencyKeyLogin = generateRandomString(30);
      final credentials = await FirebaseAppleAuthService().signInWithApple();
      if (!context.mounted) return false;
      // final auth = await AuthServiceHttp(context).appleLogin(credentials.authorizationCode, credentials.identityToken);
      // if (auth == null) throw Exception('Backend menolak login Apple.');
      final auth = UserAuth(user: User(id: 1, uuid: credentials.identityToken, email: credentials.email, name: credentials.givenName));
      _isGuestMode = false;
      await setAuth(auth, context: context);
      await SharedPrefUsers.saveInitialUser();
      if (!context.mounted) return false;
      startScreenRemoveAll(context, const MainNavbarScreen());
      return true;
    } catch (e, s) {
      clog('Terjadi masalah saat login Apple: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString(),);
      if (context.mounted) showSnackBar(context, context.tr('auth.apple_failed'));
      return false;
    }
  }

  /// Fungsi untuk mengisiasi data user di awal dengan mengambil data tersimpan di dalam Shared Preferences
  Future<bool> initialize(bool isProd, {BuildContext? contexts, bool? init}) async {
    UserAuth? userAuth = await SharedPrefAuth.getAuth(isProd);
    if (userAuth != null) {
      _auth = userAuth;
      _phoneNumber = _auth!.user.phoneNumber ?? '';
      try {
        clog("🔵 DATA AUTH USER ${isProd ? "PRODUCTION" : "STAGING"} DI LOCAL STORAGE:\n${jsonEncode(_auth?.toJson()).convertToJsonStyle}");
      } catch (e, s) {
        clog('Terjadi masalah saat log auth: $e\n$s');
      } finally {
        notifyListeners();
      }
      return true;
    } else {
      BuildContext? context = NavigatorProvider.context;
      if (contexts != null && contexts.mounted) context = contexts;
      if (context != null && context.mounted) {
        if (init == null || init == false) {
          showRegularBottomSheet(
            context: context,
            title: "Data profil Anda tidak ditemukan",
            description: "Data Anda tidak ditemukan. Harap masuk kembali untuk memperbarui data Anda.",
            labelButton: "Masuk ulang",
            onTap: () async {
              if (context != null && context.mounted) {
                GlobalData.isUnautheticated = !GlobalData.isUnautheticated;
                await UserProvider.read(context)?.setAuth(null);
                if (context!.mounted) {
                  MainNavbarProvider.read(context).changePageIndex(context, 0);
                  startScreenRemoveAll(context, const LoginScreen(showSavedAccount: true));
                }
              }
            },
          );
        }
      }
    }
    return false;
  }

  /// Fungsi ketika pengguna melakukan request OTP
  Future<bool> requestOTP({BuildContext? context, required String phoneNumber, required bool fromGuestMode}) async {
    try {
      _phoneNumber = phoneNumber;
      return await AuthServiceHttp(context).requestOtp(phoneNumber);
    } catch (e, s) {
      clog('Terjadi masalah saat requestOTP: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Fungsi ketika pengguna melakukan verify OTP
  Future<bool> verifyOtp({BuildContext? context, required String otpCode}) async {
    try {
      UserAuth? auth = await AuthServiceHttp(context).verifyOtp(_phoneNumber, otpCode);
      if (auth != null) {
        if (context != null && context.mounted) {
          await setAuth(auth, context: context);
        } else {
          await setAuth(auth);
        }
        return true;
      }
      return false;
    } catch (e, s) {
      clog('Terjadi masalah saat verifyOtp: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Fungsi untuk mengecek data yang harus diperlukan oleh mitra untuk dapat menggunakan fitur aplikasi sepenuhnya
  bool checkUserProfileData(BuildContext context, {bool? showDialog}) {
    if (_auth != null) {
      if (_auth!.user.name == null || _auth!.user.name?.trim() == '') {
        clog("DATA USER NGGAK KOMPLIT");
        if (showDialog == null || showDialog) {}
        return false;
      }
    } else {
      clog("DATA AUTH KOSONG");
      return false;
    }
    clog("DATA USER KOMPLIT");
    return true;
  }

  /// Fungsi untuk menetapkan data Auth/User aktif saat ini dan menyimpannya ke Shared Preferences
  Future<void> setAuth(UserAuth? value, {BuildContext? context}) async {
    try {
      _auth = value;
      if (_auth == null) await SharedPrefAuth.removeAuth(GlobalData.initFromProduction);
      if (_auth != null) {
        await SharedPrefAuth.setAuth(_auth!, GlobalData.initFromProduction);
        if (context != null && context.mounted && _auth?.user.phoneNumber?.trim() != "") {
          await SharedPrefSavedUsers.saveNewSavedUser(context, _auth!.user.name ?? 'Pengguna', _auth!.user.phoneNumber ?? "",);
        }
      }
      if ((_auth != null) && _auth!.user.phoneNumber != '') _phoneNumber = _auth!.user.phoneNumber ?? "";
      notifyListeners();
    } catch (e, s) {
      clog('Terjadi masalah saat setAuth: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    }
  }

  /// Fungsi ketika pengguna melakukan logout
  Future<bool> logout({BuildContext? context}) async {
    try {
      // final isSuccess = await AuthServiceHttp(context).logout();
      final isSuccess = true;
      if (isSuccess) {
        await setAuth(null);
        if (context != null && context.mounted) {
          MainNavbarProvider.read(context).changePageIndex(context, 0);
          startScreenRemoveAll(context, const LoginScreen(showSavedAccount: true));
        }
        notifyListeners();
        return true;
      }
      return false;
    } catch (e, s) {
      clog('Terjadi masalah saat logout: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  static UserProvider? read(BuildContext context) => !context.mounted ? null : context.read();
  static UserProvider? watch(BuildContext context) => !context.mounted ? null : context.watch();
}
