import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/_setting_value/constant_log_app.dart';
import '../../core/constant_values/constant_asset.dart';
import '../../core/global_values/global_app_info.dart';
import '../../core/global_values/global_data.dart';
import '../../core/local_storages/shared_preferences/user/shared_user.dart';
import '../../core/services/firebase/firebase_remote_config.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/state_management/providers/_settings/dev_mode_provider.dart';
import '../../core/state_management/providers/_settings/log_app_provider.dart';
import '../../core/state_management/providers/_settings/notification_provider.dart';
import '../../core/state_management/providers/_settings/permission_provider.dart';
import '../../core/state_management/providers/_settings/preference_provider.dart';
import '../../core/state_management/providers/_settings/security_provider.dart';
import '../../core/state_management/providers/_utilities/navigator_provider.dart';
import '../../core/state_management/providers/_utilities/ntp_provider.dart';
import '../../core/state_management/providers/auth/user_provider.dart';
import '../../core/utilities/functions/add_logs_func.dart';
import '../../core/utilities/functions/input_func.dart';
import '../../core/utilities/functions/logger_func.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/functions/page_routes_func.dart';
import '../../core/utilities/functions/system_func.dart';
import '../../ui/_components/media/media_widgets.dart';
import '../_components/custom_page_animation/pa_blur.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_text/custom_text.dart';
import '../_components/divider/custom_divider.dart';
import '../page_main/_global_pages/main_navbar_screen.dart';
import '../page_main/_global_pages/on_force_update_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => !AppearanceSettingProvider.read(context).isInitialized ? _initData() : null);
  }

  /// Fungsi untuk mengisiasi data saat pertama kali aplikasi dijalankan
  Future<void> _initData() async {
    if (!mounted) return;
    final appearanceProvider = AppearanceSettingProvider.read(context);
    appearanceProvider.markAsInitialized();
    await appearanceProvider.getData();
    appearanceProvider.notifyAll();
    if (!mounted) return; await PreferenceSettingProvider.read(context).getData();
    if (!mounted) return; await NotificationSettingProvider.read(context).getData();
    if (!mounted) return; await PermissionSettingProvider.read(context).getLocationPermissionStatus();
    if (!mounted) return; await SecuritySettingProvider.read(context).getData();
    if (!mounted) return; await LogAppSettingProvider.read(context).automaticallyDeleteLogAppWhenDateReached(context);
    if (!mounted) return; await DevModeProvider.read(context).initData(true);
    if (!mounted) return; await NtpProvider.read(context).initialize(context);
    if (!mounted) return; await SharedPrefUsers.getInitialUser().then((value) async {
      if (!mounted) return;
      await UserProvider.read(context)?.initialize(contexts: context, GlobalData.initFromProduction, init: true).then((value2) async {
        if (!mounted) return;
        await _setInitialRoute(value, value2);
      });
    });
  }

  /// Fungsi untuk menentukan halaman awal aplikasi
  Future<void> _setInitialRoute(bool? isUserHasOpenedApp, bool isUserAuthDataAvailable) async {
    if (!mounted) return;
    hideKeyboard();
    GlobalData.idempotencyKeyLogin = generateRandomString(30);
    await checkBuildTypeAndFirebaseConfiguration();
    if (GlobalData.initFromProduction) await checkLatestVersionOnProduction();
    if (!mounted) return;
    final int currentBuildVersion = int.tryParse(appBuildNumber ?? "0") ?? 0;
    final bool isBelowMinimumVersion = FirebaseRemoteConfigs.minimumBuildNumberOnProduction > 0 && currentBuildVersion < FirebaseRemoteConfigs.minimumBuildNumberOnProduction;
    if (isBelowMinimumVersion) {
      startScreenRemoveAll(context, OnForceUpdateScreen(showAppBar: false));
      return;
    }
    if (isUserHasOpenedApp == null || isUserHasOpenedApp == false) return startScreenFade(context, OnboardingScreen(asInitial: true));
    if (isUserHasOpenedApp == true && isUserAuthDataAvailable == false) {
      await checkLatestVersionOnStaging();
      if (!mounted) return;
    }
    try {
      await checkLatestVersionOnStaging();
      if (!mounted) return;
      await Future.wait([
        /// Jalankan fungsi untuk mengambil data awal pengguna sebelum masuk ke app (opsional)
      ], eagerError: false);
    } catch (e, s) {
      clog('Terjadi masalah saat setInitialRoute: $e\n$s');
      addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: '$e\n$s');
      if (!kDebugMode) FirebaseCrashlytics.instance.recordError(e, s, fatal: true);
    } finally {
      BuildContext? contexts = mounted ? context : NavigatorProvider.context;
      if (contexts != null && contexts.mounted) {
        final provider = AppearanceSettingProvider.read(contexts);
        provider.setThemeType(contexts, provider.themeType.text(contexts));
        startScreenRemoveAll(contexts, MainNavbarScreen());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppearanceSettingProvider>(
      builder: (context, provider, child) {
        if (provider.isTabletMode.condition) {
          if (getMediaQueryWidth(context) > provider.tabletModePixel.value) return _setTabletLayout(context);
          if (getMediaQueryWidth(context) < provider.tabletModePixel.value) return _setPhoneLayout(context);
        }
        return _setPhoneLayout(context);
      }
    );
  }

  Widget _setPhoneLayout(BuildContext context) {
    return CustomScaffold(
      canPop: false,
      useExtension: true,
      padding: EdgeInsets.zero,
      backgroundColor: Color(0xFF2E0948),
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context) {
    return CustomScaffold(
      canPop: false,
      useExtension: true,
      padding: EdgeInsets.zero,
      backgroundColor: Color(0xFF2E0948),
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context) {
    return Stack(
      children: [
        PageAnimationBlur(
          durationOpacity: 800,
          durationBlur: 400,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              loadImageAssetSVG(path: iconLogoNoBgSVG, width: 80, height: 80, colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn)),
              ColumnDivider(space: 2),
              Center(
                child: CText(text: appNameText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
