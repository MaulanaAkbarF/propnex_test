import 'dart:async';
import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:boilerplate_2026/core/utilities/functions/page_routes_func.dart';
import 'package:build_info/build_info.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_styled_toast_updated/flutter_styled_toast.dart';
import 'package:flutter_upgrade_version/flutter_upgrade_version.dart' as upgrade;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../ui/_components/custom_text/custom_text.dart';
import '../../../ui/_components/divider/custom_divider.dart';
import '../../../ui/_components/modal_bottom_sheet/exception_bottom_sheet.dart';
import '../../../ui/page_main/_global_pages/on_has_update_screen.dart';
import '../../../ui/page_main/_global_pages/on_wrong_config_screen.dart';
import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../global_values/_global_setting.dart';
import '../../global_values/global_app_info.dart';
import '../../global_values/global_data.dart';
import '../../services/firebase/firebase_remote_config.dart';
import '../../services/http_services/exceptions.dart';
import '../theme_configs/textstyles.dart';
import '../theme_configs/themecolors.dart';
import 'add_logs_func.dart';
import 'convert_response_func.dart';
import 'date_and_time_func.dart';
import 'logger_func.dart';

/// Fungsi untuk menampilkan SnackBar (pemberitahuan di bawah layar)
void showSnackBar(BuildContext context, String text, {Icon? icon, int? duration, Function()? onVisible}){
  SnackBar snackBar = SnackBar(
    content: Row(
      children: [
        if (icon != null)...[
          icon,
          RowDivider(),
        ],
        Expanded(child: CText(text: text, style: TextStyles.semiMedium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context), fontWeight: FontWeight.bold))),
      ],
    ),
    backgroundColor: ThemeColors.primaryLowFill(context),
    behavior: SnackBarBehavior.floating,
    duration: Duration(milliseconds: duration ?? 2000),
    onVisible: onVisible,
  );
  ScaffoldMessenger.of(context).showSnackBar(
    snackBar,
    snackBarAnimationStyle: AnimationStyle(
      curve: Curves.easeInOutCubic,
      duration: Duration(milliseconds: 600),
      reverseCurve: Curves.easeInOutCubic,
      reverseDuration: Duration(milliseconds: 300),
    )
  );
}

/// Fungsi untuk menampilkan Toast (pemberitahuan mengambang)
void showToastTop(
    BuildContext context,
    {
      String? text,
      Widget? toastWidget,
      StyledToastAnimation? animation,
      StyledToastAnimation? animationReverse,
      Alignment? align,
      Color? backgroundColor
    }
){
  if (toastWidget != null){
    showToastWidget(
      toastWidget,
      context: context,
      animation: animation ?? StyledToastAnimation.slideFromTopFade,
      reverseAnimation: animationReverse ?? StyledToastAnimation.slideToTopFade,
      position: StyledToastPosition(align: align ?? Alignment.topCenter, offset: 0.0),
      startOffset: const Offset(0.0, -3.0),
      reverseEndOffset: const Offset(0.0, -3.0),
      duration: const Duration(seconds: 4),
      animDuration: const Duration(seconds: 1),
      curve: Curves.fastLinearToSlowEaseIn,
      reverseCurve: Curves.fastOutSlowIn
    );
  } else {
    showToast(
      text ?? "Terjadi Masalah!",
      backgroundColor: backgroundColor ?? ThemeColors.surface(context),
      textStyle: TextStyles.small(context). copyWith(color: ThemeColors.onSurface(context)),
      context: context,
      animation: StyledToastAnimation.slideFromTopFade,
      reverseAnimation: StyledToastAnimation.slideToTopFade,
      position: const StyledToastPosition(align: Alignment.topCenter, offset: 0.0),
      startOffset: const Offset(0.0, -3.0),
      reverseEndOffset: const Offset(0.0, -3.0),
      duration: const Duration(seconds: 4),
      animDuration: const Duration(seconds: 1),
      curve: Curves.fastLinearToSlowEaseIn,
      reverseCurve: Curves.fastOutSlowIn
    );
  }
}

/// Fungsi untuk menyalin teks/string
void copyText(BuildContext context, String value, {String? response, Icon? icon, int? duration}) {
  Clipboard.setData(ClipboardData(text: value)).then((_) {
    if (context.mounted) showSnackBar(context, response ?? 'Teks disalin', icon: icon, duration: duration);
  });
}

/// Fungsi untuk menempilkan teks/string
Future<String> pasteText() async {
  ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
  clog("Pasted text: ${data?.text}");
  if (data != null && data.text != null) return data.text!;
  return "";
}

void hideKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
  SystemChannels.textInput.invokeMethod('TextInput.hide');
}

/// Fungsi untuk mengecek konektivas internet pengguna
Future<bool> checkInternetConnectivity({BuildContext? context, String? url, bool? showErrorBottomSheet}) async {
  try{
    List<ConnectivityResult> connectivityResult = await Connectivity().checkConnectivity().timeout(Duration(seconds: 3));
    // clog('🔵 Connectivity Result: ${connectivityResult.toString()}');
    if (connectivityResult.contains(ConnectivityResult.none)) {
      if (context != null && context.mounted && !GlobalData.isNotConnected){
        GlobalData.isNotConnected = !GlobalData.isNotConnected;
        Timer(Duration(seconds: 3), () => GlobalData.isNotConnected = false);
        showExceptionModalBottomSheet(context, NetworkException(status: 503, description: "", message: ''), DioException(requestOptions: RequestOptions()), url ?? "", showErrorBottomSheet ?? true);
      }
      return false;
    }
    return true;
  } catch (e, s) {
    clog('Terjadi kesalahan saat checkInternetConnectivity: $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return false;
  }
}

Future<void> tryOpenSettingFromCustomDialogPermission(BuildContext context, AppSettingsType type) async {
  try {
    await AppSettings.openAppSettings(type: type);
    if (context.mounted) Navigator.pop(context);
  } catch (e, s){
    clog('Terjadi masalah saat openAppSettings "${type.name}": $e\n$s');
    await AppSettings.openAppSettings(type: AppSettingsType.settings);
    if (context.mounted) Navigator.pop(context);
  }
}

/// Fungsi untuk mengirim/berbagi konten melalui aplikasi yang dipilih (seperti WhatsApp, Telegram dll)
/// Fungsi ini mendukung pengirimkan Foto, Video, Dokumen, Suara, URL dan Teks
Future<bool> shareContent(BuildContext context, String content, {String? subject, List<XFile>? imageFiles}) async {
  try {
    final box = context.findRenderObject();
    Rect? sharePositionOrigin;

    if (box == null) return false;
    if (box is RenderBox) {
      sharePositionOrigin = box.localToGlobal(Offset.zero) & box.size;
    } else if (box is RenderSliverList) {
      /// Kamu mungkin perlu logika khusus untuk mendapatkan posisi dari Sliver
      /// Ini adalah pendekatan sederhana sebagai alternatif
      sharePositionOrigin = Rect.fromLTWH(0, 0, 100, 100);
    }

    if (imageFiles != null && imageFiles.isNotEmpty) {
      await SharePlus.instance.share(ShareParams(files: imageFiles, text: content, subject: subject, sharePositionOrigin: sharePositionOrigin));
    } else {
      final Uri? uri = Uri.tryParse(content);
      if (uri != null && uri.hasScheme){
        await SharePlus.instance.share(ShareParams(uri: Uri.parse(content), text: content, subject: subject, sharePositionOrigin: sharePositionOrigin));
      } else {
        await SharePlus.instance.share(ShareParams(title: content, text: content, subject: subject, sharePositionOrigin: sharePositionOrigin));
      }
    }
    return true;
  } catch (e, s) {
    clog('Terjadi kesalahan saat shareContent: $e\n$s');
    await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    return false;
  }
}

/// Fungsi untuk mendapatkan nilai String dari device yang digunakan
/// Mengembalikan: "android", "iOS", "macOS", "windows", "linux", "web", atau "fuchsia"
String getPlatformName() {
  if (kIsWeb) return 'web';
  return defaultTargetPlatform.name;
}

/// Fungsi untuk mengambil data informasi umum perangkat pengguna
Future<void> getGlobalDeviceInfo() async {
  try{
    // try {
    //   GlobalDeviceInfo.isDeviceHasJailbreaked = await FlutterJailbreakDetectionPlus.jailbroken;
    //   GlobalDeviceInfo.isDeviceOnDeveloperMode = await FlutterJailbreakDetectionPlus.developerMode;
    // } catch (e, s) {
    //   clog('Terjadi masalah saat mengecek status Jailbreak: $e\n$s');
    // }

    if (Platform.isAndroid) {
      AndroidDeviceInfo deviceInfo = await DeviceInfoPlugin().androidInfo;
      GlobalDeviceInfo.id = deviceInfo.id;
      GlobalDeviceInfo.brand = deviceInfo.brand;
      GlobalDeviceInfo.model = deviceInfo.model;
      GlobalDeviceInfo.device = deviceInfo.device;
      GlobalDeviceInfo.manufacturer = deviceInfo.manufacturer;
      GlobalDeviceInfo.board = deviceInfo.board;
      GlobalDeviceInfo.hardware = deviceInfo.hardware;
      GlobalDeviceInfo.versionRelease = deviceInfo.version.release;
      GlobalDeviceInfo.versionSdkInt = deviceInfo.version.sdkInt;
      GlobalDeviceInfo.versionCodeName = deviceInfo.version.codename;
      GlobalDeviceInfo.isPhysicalDevice = deviceInfo.isPhysicalDevice;
      GlobalDeviceInfo.freeDisk = deviceInfo.freeDiskSize;
      GlobalDeviceInfo.ramSize = deviceInfo.physicalRamSize;
      GlobalDeviceInfo.availableRam = deviceInfo.availableRamSize;
      GlobalDeviceInfo.lowRamDevice = deviceInfo.isLowRamDevice;
      clog('Sukses mendapatkan info perangkat Android');
      clog(GlobalDeviceInfo.toJson());
    } else if (Platform.isIOS) {
      IosDeviceInfo deviceInfo = await DeviceInfoPlugin().iosInfo;
      GlobalDeviceInfo.id = deviceInfo.identifierForVendor ?? GlobalData.randomDeviceIdentifier;
      GlobalDeviceInfo.brand = "Apple";
      GlobalDeviceInfo.model = deviceInfo.utsname.machine;
      GlobalDeviceInfo.device = deviceInfo.name;
      GlobalDeviceInfo.manufacturer = "Apple";
      GlobalDeviceInfo.board = deviceInfo.utsname.nodename;
      GlobalDeviceInfo.hardware = deviceInfo.utsname.machine;
      GlobalDeviceInfo.versionRelease = deviceInfo.systemVersion;
      GlobalDeviceInfo.versionSdkInt = 0;
      GlobalDeviceInfo.versionCodeName = deviceInfo.systemName;
      GlobalDeviceInfo.isPhysicalDevice = deviceInfo.isPhysicalDevice;
      GlobalDeviceInfo.freeDisk = deviceInfo.freeDiskSize;
      GlobalDeviceInfo.ramSize = deviceInfo.physicalRamSize;
      GlobalDeviceInfo.availableRam = deviceInfo.availableRamSize;
      GlobalDeviceInfo.lowRamDevice = false;
      clog('Sukses mendapatkan info perangkat iOS');
      clog(GlobalDeviceInfo.toJson());
    }
  } catch (e, s){
    clog('Terjadi kesalahan saat getGlobalDeviceInfo: $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
  }
}

/// Fungsi untuk memperbarui data informasi sumber daya perangkat pengguna
Future<void> fetchHardwareResourcesAvailables() async {
  if (Platform.isAndroid) {
    AndroidDeviceInfo deviceInfo = await DeviceInfoPlugin().androidInfo;
    GlobalDeviceInfo.freeDisk = deviceInfo.freeDiskSize;
    GlobalDeviceInfo.availableRam = deviceInfo.availableRamSize;
    clog('Sukses memperbarui sisa sumber daya perangkat Android');
    clog(GlobalDeviceInfo.toJson());
  } else if (Platform.isIOS) {
    IosDeviceInfo deviceInfo = await DeviceInfoPlugin().iosInfo;
    GlobalDeviceInfo.freeDisk = deviceInfo.freeDiskSize;
    GlobalDeviceInfo.availableRam = deviceInfo.availableRamSize;
    clog('Sukses memperbarui sisa sumber daya perangkat iOS');
    clog(GlobalDeviceInfo.toJson());
  }
}

/// Fungsi untuk mengambil data informasi versi perangkat
Future<void> getPackageInfo() async {
  try {
    final packageInfo = await PackageInfo.fromPlatform();
    final buildInfo = await BuildInfo.fromPlatform();
    localAppVersionText = 'v${packageInfo.version}, Build ${packageInfo.buildNumber}. Updated: ${formattedDate(null, buildInfo?.buildDate.toString() ?? appLastUpdates.toString(), returnFormat: "dd MMMM yyyy")}';
    localAppBuildName = packageInfo.version;
    localAppBuildNumber = packageInfo.buildNumber;
    buildSignature = packageInfo.buildSignature;
    installTime = packageInfo.installTime ?? buildInfo?.installDate ?? DateTime.now();
  } catch (e, s){
    clog('Terjadi kesalahan saat getPackageInfo: $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
  }
}

/// Fungsi untuk menentukan akses orientasi aplikasi
/// Jika pengguna mengaktifkan orientasi vertikal, maka aplikasi tidak dapat diputar
/// Jika pengguna menonaktifkan orientasi vertikal, maka aplikasi dapat diputar
Future<void> getPlatformOrientation() async {
  if (GlobalSettingAppearances.preferredOrientation) {
    clog('Orientasi penuh aplikasi');
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  } else {
    clog('Orientasi vertikal aplikasi');
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  }
}

/// Hapus semua cache aplikasi
Future<void> clearAllCache() async {
  try {
    await DefaultCacheManager().emptyCache();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();

    final tempDir = await getTemporaryDirectory();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
      await tempDir.create();
      clog("Cache sementara berhasil dihapus");
    }

    final cacheDir = await getApplicationCacheDirectory();
    if (cacheDir.existsSync()) {
      await cacheDir.delete(recursive: true);
      await cacheDir.create();
      clog("Cache aplikasi berhasil dihapus");
    }

  } catch (e, s) {
    clog("Terjadi masalah saat clearAllCache: $e\n$s");
    await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
  }
}

Future<void> checkBuildTypeAndFirebaseConfiguration() async {
  if (GlobalData.initFromProduction && Firebase.apps.first.options.projectId == 'boilerplate-e8842'
      || !GlobalData.initFromProduction && Firebase.apps.first.options.projectId == 'boilerplate-prod') {
    await startNavigatorPush(OnWrongConfigScreen(showAppBar: false));
  }
}

Future<void> checkLatestVersionOnStaging() async {
  if (GlobalData.initFromProduction == true) return;
  int buildVersionRemote = funcResponseToInt(FirebaseRemoteConfigs.latestBuildNumberOnStaging);
  int buildVersionLocal = funcResponseToInt(appBuildNumber);
  clog("Versi Build Remote: $buildVersionRemote, Versi Build Local: $buildVersionLocal");
  if (buildVersionRemote > buildVersionLocal) await startNavigatorPush(OnHasUpdateScreen());
  // if (GlobalData.initFromProduction == false){
  //   if (RemoteConfigSettingData.appBuildVersionOnRemoteConfig != appBuildVersion) await startNavigatorPush(OnHasUpdateScreen());
  // }
}

Future<bool> checkLatestVersionOnProduction() async {
  bool isUpdateAvailable = false;
  if (Platform.isAndroid) {
    upgrade.InAppUpdateManager manager = upgrade.InAppUpdateManager();
    try {
      upgrade.AppUpdateInfo? appUpdateInfo = await manager.checkForUpdate();
      if (appUpdateInfo == null) {
        clog("Informasi update tidak tersedia");
        await addLogApp(level: ListLogAppLevel.low.level, title: "Informasi update tidak tersedia", logs: "");
        return false;
      }

      clog("Informasi update: ${appUpdateInfo.toJson()}");
      await addLogApp(level: ListLogAppLevel.negligible.level, title: "Informasi update Android", logs: "${appUpdateInfo.toJson()}");
      if (appUpdateInfo.updateAvailability == upgrade.UpdateAvailability.developerTriggeredUpdateInProgress) {
        isUpdateAvailable = true;
        await manager.startAnUpdate(type: upgrade.AppUpdateType.immediate);
      } else if (appUpdateInfo.updateAvailability == upgrade.UpdateAvailability.updateAvailable) {
        isUpdateAvailable = true;
        if (appUpdateInfo.immediateAllowed) {
          await manager.startAnUpdate(type: upgrade.AppUpdateType.immediate);
        } else if (appUpdateInfo.flexibleAllowed) {
          await manager.startAnUpdate(type: upgrade.AppUpdateType.flexible);
        } else {
          clog('Update tersedia, tapi metode Immediate/Flexible tidak diizinkan.');
        }
      }
    } catch (e, s) {
      clog("Terjadi masalah saat mengecek update Android: $e\n$s");
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }
  } else if (Platform.isIOS) {
    try {
      upgrade.VersionInfo? upgradeVersionInfo = await upgrade.UpgradeVersion.getiOSStoreVersion(
        packageInfo: upgrade.PackageInfo(),
        regionCode: "ID",
      );

      clog('iOS Store Version: ${upgradeVersionInfo.localVersion}');
      await addLogApp(level: ListLogAppLevel.negligible.level, title: "Informasi update iOS", logs: "${upgradeVersionInfo.toJson()}");
      isUpdateAvailable = upgradeVersionInfo.canUpdate;
    } catch (e, s) {
      clog("Terjadi masalah saat mengecek update iOS: $e\n$s");
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }
  }
  return isUpdateAvailable;
}

/// Fungsi untuk keluar dari aplikasi
void quitApp() {
  SystemNavigator.pop();
  exit(0);
}

/// Fungsi untuk mematikan proses aplikasi secara keras pada level OS. Menghindari bypass hooking pada System.exit / exit(0) saat ancaman keamanan kritis terdeteksi
Future<void> forceKillApp() async {
  try {
    const platform = MethodChannel('com.boilerplate.security/channel');
    await platform.invokeMethod('killProcess');
  } catch (_) {
  } finally {
    quitApp();
  }
}