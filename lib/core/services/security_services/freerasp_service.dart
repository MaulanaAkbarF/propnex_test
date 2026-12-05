import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:freerasp/freerasp.dart';

import '../../../gitignore.dart';
import '../../../ui/_components/modal_bottom_sheet/regular_bottom_sheet.dart';
import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../global_values/global_data.dart';
import '../../state_management/providers/_utilities/navigator_provider.dart';
import '../../state_management/providers/auth/user_provider.dart';
import '../../utilities/functions/add_logs_func.dart';
import '../../utilities/functions/logger_func.dart';
import '../../utilities/functions/system_func.dart';
import '../../utilities/theme_configs/themecolors.dart';
import '../http_services/endpoints/auth/security_services.dart';

/// Layanan Runtime Application Self-Protection (RASP) untuk perlindungan aplikasi dari root, hook, emulator, tampering, dan manipulasi lokasi
class FreeRaspService {
  FreeRaspService._();
  static final FreeRaspService instance = FreeRaspService._();

  bool _isInitialized = false;
  final Set<String> _reportedThreats = {};
  bool _isGracefulThreatModalOpen = false;

  static const _securityChannel = MethodChannel('com.boilerplate.security/channel');

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      if (freeraspSha256Base64GercepinRelease.isEmpty && freeraspSha256Base64Debug.isEmpty) {
        clog('⚠️ [freeRASP] Hash sertifikat signing belum dikonfigurasi di gitignore.dart. Inisialisasi dilewati.');
        return;
      }
      clog('🟡 menjalankan inisiasi freeRASP');
      final ThreatCallback callback = _buildThreatCallback();
      Talsec.instance.attachListener(callback);
      final TalsecConfig config = _buildConfig();
      await Talsec.instance.start(config);
      _isInitialized = true;
      clog('🟢 freeRASP berhasil diinisialisasi');
      addLogApp(level: ListLogAppLevel.negligible.level, title: 'freeRASP Security', logs: 'freeRASP aktif (Production: ${!kDebugMode && GlobalData.initFromProduction})');
    } catch (e, s) {
      clog('🔴 Gagal inisialisasi freeRASP: $e\n$s');
      addLogApp(level: ListLogAppLevel.severe.level, title: 'freeRASP Initialization Error', logs: '$e\n$s');
      if (!kDebugMode) FirebaseCrashlytics.instance.recordError(e, s, reason: 'freeRASP Initialization Failure');
    }
  }

  TalsecConfig _buildConfig() {
    final bool isProduction = !kDebugMode && GlobalData.initFromProduction;
    final String androidPackageName = isProduction ? 'com.gercepin.app' : 'com.gercepin.app.staging';

    final List<String> hashes = [
      if (freeraspSha256Base64GercepinRelease.isNotEmpty) freeraspSha256Base64GercepinRelease,
      if ((kDebugMode || !isProduction) && freeraspSha256Base64Debug.isNotEmpty) freeraspSha256Base64Debug,
    ];

    return TalsecConfig(
      androidConfig: AndroidConfig(
        packageName: androidPackageName,
        signingCertHashes: hashes,
        supportedStores: ['com.android.vending'],
      ),
      iosConfig: IOSConfig(
        bundleIds: ['com.gercepin.app'],
        teamId: iosTeamId,
      ),
      watcherMail: freeraspWatcherEmail,
      isProd: isProduction,
    );
  }

  /// Daftar listener untuk setiap kategori ancaman keamanan
  ThreatCallback _buildThreatCallback() {
    return ThreatCallback(
      onPrivilegedAccess: () => _handleThreat('PrivilegedAccess (Root / Jailbreak)', isCritical: true),
      onHooks: () => _handleThreat('Hooking Framework (Frida / Xposed)', isCritical: true),
      onAppIntegrity: () => _handleThreat('App Integrity / Signature Tampered', isCritical: false), /// Atur ke true jika sudah setup App Integrity
      onLocationSpoofing: () => _handleLocationSpoofingThreat(),
      onTimeSpoofing: () => _handleTimeSpoofingThreat(),
      onAutomation: () => _handleThreat('Automation Tool Detected', isCritical: true),
      onMalware: (List<SuspiciousAppInfo?> apps) {
        final String appList = apps.whereType<SuspiciousAppInfo>().map((a) => a.packageInfo.packageName).join(', ');
        _handleThreat('Malware Detected: $appList', isCritical: true);
      },
      onSimulator: () => _handleThreat('Simulator / Emulator Environment', isCritical: false),
      onDebug: () => _handleThreat('Debugger Attached', isCritical: true),
      onDevMode: () => _handleThreat('Developer Mode Active', isCritical: false),
      onADBEnabled: () => _handleThreat('ADB Debugging Active', isCritical: false),
      onUnofficialStore: () => _handleThreat('Unofficial Installation Store', isCritical: false),
      onObfuscationIssues: () => _handleThreat('Obfuscation / ProGuard Issue', isCritical: false),
      onBootloader: () => _handleThreat('Unlocked Bootloader', isCritical: false),
      // onDeviceBinding: () => _handleDeviceBindingThreat(),
      onDeviceBinding: () => _handleThreat('Device Binding Altered (Clone App / Parallel Space)', isCritical: false), /// Jika mendapati banyak pengguna mengeksploitasi voucher/profit lewat Parallel Space, barulah diset true
      onMultiInstance: () => _handleThreat('Multi Instance Detected', isCritical: false),
      // onSystemVPN: () => _handleSystemVPNThreat(),
      onSystemVPN: () => _handleThreat('System VPN Active', isCritical: false),
      onScreenshot: () => _handleThreat('Screenshot Captured', isCritical: false),
      onScreenRecording: () => _handleThreat('Screen Recording Active', isCritical: false),
      onDeviceID: () => _handleThreat('App Reinstalled (Device ID Changed)', isCritical: false),
      onPasscode: () => _handleThreat('Passcode Not Set', isCritical: false),
      onSecureHardwareNotAvailable: () => _handleThreat('Secure Hardware Not Available', isCritical: false),
      // onUnsecureWiFi: () => _handleThreat('Unsecure WiFi Connection', isCritical: false),
    );
  }

  /// Handle respons ancaman yang terdeteksi oleh freeRASP
  Future<void> _handleThreat(String threatName, {required bool isCritical, bool isGraceful = false}) async {
    if (isGraceful) {
      await _showGracefulThreatModal(
        threatName: threatName,
        detailLog: threatName,
        titleBuilder: (context) => context.tr('bottomsheet_security_general_threat.title'),
        descriptionBuilder: (context) {
          final String baseDesc = context.tr('bottomsheet_security_general_threat.description', namedArgs: {'threat': threatName});
          final String instruction = context.tr('bottomsheet_security_general_threat.instruction');
          return '$baseDesc\n\n$instruction';
        },
      );
      return;
    }

    clog('⚠️ [freeRASP] Ancaman terdeteksi: $threatName (Kritis: $isCritical)');
    if (!isCritical && _reportedThreats.contains(threatName)) return;
    _reportedThreats.add(threatName);
    addLogApp(level: isCritical ? ListLogAppLevel.critical.level : ListLogAppLevel.moderate.level, title: 'Security Threat: $threatName', logs: 'freeRASP mendeteksi ancaman runtime: $threatName');
    if (!kDebugMode) FirebaseCrashlytics.instance.recordError(Exception('freeRASP Threat: $threatName'), StackTrace.current, fatal: isCritical);

    if (isCritical && kReleaseMode) {
      try {
        BuildContext? context = NavigatorProvider.context;
        if (context != null && context.mounted) {
          await Future.delayed(const Duration(milliseconds: 500)).then((_) async => context.mounted ? await UserProvider.read(context)?.setAuth(null) : clog("Context Unmounted"));
          if (context.mounted) await SecurityServiceHttp(context).reportFreeRaspThread(context);
        }
      } catch (e) {
        clog('Gagal kirim log ancaman: $e');
      } finally {
        await forceKillApp();
      }
    }
  }

  /// Handler khusus untuk ancaman Location Spoofing (Mock GPS).
  /// Mengambil daftar aplikasi mock location via platform channel dan menampilkan modal bottom sheet graceful
  Future<void> _handleLocationSpoofingThreat() async {
    String threatDetail = 'Location Spoofing (Mock GPS)';
    List<String> appDetails = [];

    if (Platform.isAndroid) {
      try {
        final List<dynamic>? apps = await _securityChannel.invokeMethod<List<dynamic>>('getMockLocationApps');
        if (apps != null && apps.isNotEmpty) {
          appDetails = apps.map((app) {
            final Map<String, dynamic> appMap = Map<String, dynamic>.from(app as Map);
            final String name = appMap['appName'] as String? ?? 'Unknown';
            final String pkg = appMap['packageName'] as String? ?? 'Unknown';
            return '$name ($pkg)';
          }).toList();

          threatDetail = 'Location Spoofing (Mock GPS) — Aplikasi terdeteksi: ${appDetails.join(', ')}';
          clog('🔍 [freeRASP] Aplikasi mock location terdeteksi: ${appDetails.join(', ')}');

          if (!kDebugMode) FirebaseCrashlytics.instance.setCustomKey('mock_location_apps', appDetails.join(', '));
        } else {
          threatDetail = 'Location Spoofing (Mock GPS) — Tidak ada aplikasi mock location spesifik teridentifikasi';
          clog('🔍 [freeRASP] Mock location aktif tapi tidak ada aplikasi spesifik teridentifikasi');
        }
      } catch (e) {
        clog('⚠️ [freeRASP] Gagal mengambil daftar aplikasi mock location: $e');
        threatDetail = 'Location Spoofing (Mock GPS) — Gagal mengidentifikasi aplikasi: $e';
      }
    }

    await _showGracefulThreatModal(
      threatName: 'Location Spoofing (Mock GPS)',
      detailLog: threatDetail,
      titleBuilder: (context) => context.tr('bottomsheet_security_location_spoofing.title'),
      descriptionBuilder: (context) {
        final String baseDesc = context.tr('bottomsheet_security_location_spoofing.description');
        final String instruction = context.tr('bottomsheet_security_location_spoofing.instruction');
        if (appDetails.isNotEmpty) {
          final String detected = context.tr('bottomsheet_security_location_spoofing.detected_apps', namedArgs: {'apps': appDetails.join(', ')});
          return '$baseDesc\n\n$detected\n\n$instruction';
        }
        return '$baseDesc\n\n$instruction';
      },
    );
  }

  Future<void> _handleTimeSpoofingThreat() => _handleLocalizedGracefulThreat(
    threatName: 'Device Time Spoofed',
    detailLog: 'Device Time Spoofed (Manipulasi Waktu Sistem)',
    logMessage: '🔍 [freeRASP] Manipulasi waktu sistem terdeteksi',
    translationKey: 'bottomsheet_security_time_spoofing',
  );

  // ignore: unused_element
  Future<void> _handleSystemVPNThreat() => _handleLocalizedGracefulThreat(
    threatName: 'System VPN Active',
    detailLog: 'System VPN Active (Koneksi VPN Aktif)',
    logMessage: '🔍 [freeRASP] Koneksi VPN sistem terdeteksi',
    translationKey: 'bottomsheet_security_vpn',
  );

  // ignore: unused_element
  Future<void> _handleDeviceBindingThreat() => _handleLocalizedGracefulThreat(
    threatName: 'Device Binding Altered',
    detailLog: 'Device Binding Altered (Aplikasi Kloning / Parallel Space)',
    logMessage: '🔍 [freeRASP] Aplikasi kloning / pengganda terdeteksi',
    translationKey: 'bottomsheet_security_device_binding',
  );

  Future<void> _handleLocalizedGracefulThreat({
    required String threatName,
    required String detailLog,
    required String logMessage,
    required String translationKey,
  }) async {
    clog(logMessage);
    await _showGracefulThreatModal(
      threatName: threatName,
      detailLog: detailLog,
      titleBuilder: (context) => context.tr('$translationKey.title'),
      descriptionBuilder: (context) {
        final String baseDesc = context.tr('$translationKey.description');
        final String instruction = context.tr('$translationKey.instruction');
        return '$baseDesc\n\n$instruction';
      },
    );
  }

  /// Bottom sheet tidak dapat ditutup. Pengguna hanya dapat menekan tombol tutup aplikasi yang akan menjalankan force close via forceKillApp().
  Future<void> _showGracefulThreatModal({
    required String threatName,
    required String Function(BuildContext context) titleBuilder,
    required String Function(BuildContext context) descriptionBuilder,
    String? detailLog,
  }) async {
    clog('⚠️ [freeRASP] Ancaman Graceful terdeteksi: $threatName');
    if (_reportedThreats.contains(threatName) && _isGracefulThreatModalOpen) return;
    _reportedThreats.add(threatName);

    addLogApp(level: ListLogAppLevel.severe.level, title: 'Security Graceful Threat: $threatName', logs: 'freeRASP mendeteksi ancaman runtime: ${detailLog ?? threatName}');
    if (!kDebugMode) FirebaseCrashlytics.instance.recordError(Exception('freeRASP Graceful Threat: ${detailLog ?? threatName}'), StackTrace.current, fatal: false);

    if (_isGracefulThreatModalOpen) return;
    try {
      BuildContext? context = NavigatorProvider.context;
      if (context == null || !context.mounted) {
        for (int i = 0; i < 10; i++) {
          await Future.delayed(const Duration(milliseconds: 500));
          context = NavigatorProvider.context;
          if (context != null && context.mounted) break;
        }
      }

      if (context != null && context.mounted) {
        _isGracefulThreatModalOpen = true;
        try {
          try {
            await SecurityServiceHttp(context).reportFreeRaspThread(context);
          } catch (e) {
            clog('Gagal kirim log ancaman graceful: $e');
          }

          if (context.mounted) {
            final String title = titleBuilder(context);
            final String description = descriptionBuilder(context);
            final String translatedClose = context.tr('button_global.close_app');
            final String labelClose = translatedClose.isNotEmpty && translatedClose != 'button_global.close_app'
                ? translatedClose
                : 'Tutup Aplikasi';
            await showRegularBottomSheet(
              context: context,
              isDismissable: false,
              title: title,
              description: description,
              labelButton: labelClose,
              buttonColor: ThemeColors.danger(context),
              onTap: () async {
                clog('🔴 [freeRASP] Pengguna menutup aplikasi dari modal ancaman keamanan ($threatName)');
                await forceKillApp();
              },
            );
          }
        } finally {
          _isGracefulThreatModalOpen = false;
        }
      } else {
        clog('⚠️ [freeRASP] Context UI tidak tersedia untuk menampilkan bottom sheet ancaman');
        if (kReleaseMode) await forceKillApp();
      }
    } catch (e, s) {
      clog('🔴 Error saat menampilkan modal Graceful Threat: $e\n$s');
      if (kReleaseMode) await forceKillApp();
    }
  }
}
