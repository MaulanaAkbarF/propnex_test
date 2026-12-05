import 'package:flutter/material.dart';

import '../../utilities/functions/logger_func.dart';

class AppLifecyclesObserver with WidgetsBindingObserver {
  static final AppLifecyclesObserver _instance = AppLifecyclesObserver._internal();
  factory AppLifecyclesObserver() => _instance;
  AppLifecyclesObserver._internal();

  bool _isInitialized = false;
  final List<VoidCallback> _backgroundCallbacks = [];
  final List<VoidCallback> _foregroundCallbacks = [];
  final List<VoidCallback> _inactiveCallbacks = [];
  final List<VoidCallback> _detachedCallbacks = [];
  final List<VoidCallback> _hiddenCallbacks = [];

  /// Init sekali aja untuk semua screen, jangan berkali-kali
  void initialize() {
    if (!_isInitialized) {
      WidgetsBinding.instance.addObserver(this);
      _isInitialized = true;
      clog('✅ AppLifecyclesObserver initialized');
    }
  }

  /// Saat dispose dijalankan, akan menghapus seluruh callback di semua screen!
  /// Jangan panggil dispose kecuali kalau mau menghapus semua callback dan memdaftarkannya lagi
  void dispose() {
    if (_isInitialized) {
      WidgetsBinding.instance.removeObserver(this);
      _backgroundCallbacks.clear();
      _foregroundCallbacks.clear();
      _inactiveCallbacks.clear();
      _detachedCallbacks.clear();
      _hiddenCallbacks.clear();
      _isInitialized = false;
      clog('🗑️ AppLifecyclesObserver disposed');
    }
  }

  /// Background callbacks (paused)
  void addBackgroundCallback(VoidCallback callback) => _backgroundCallbacks.add(callback);
  void removeBackgroundCallback(VoidCallback callback) => _backgroundCallbacks.remove(callback);

  /// Foreground callbacks (resumed)
  void addForegroundCallback(VoidCallback callback) => _foregroundCallbacks.add(callback);
  void removeForegroundCallback(VoidCallback callback) => _foregroundCallbacks.remove(callback);

  /// Inactive callbacks
  void addInactiveCallback(VoidCallback callback) => _inactiveCallbacks.add(callback);
  void removeInactiveCallback(VoidCallback callback) => _inactiveCallbacks.remove(callback);

  /// Detached callbacks
  void addDetachedCallback(VoidCallback callback) => _detachedCallbacks.add(callback);
  void removeDetachedCallback(VoidCallback callback) => _detachedCallbacks.remove(callback);

  /// Hidden callbacks
  void addHiddenCallback(VoidCallback callback) => _hiddenCallbacks.add(callback);
  void removeHiddenCallback(VoidCallback callback) => _hiddenCallbacks.remove(callback);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        clog('🟢 App RESUMED - Running foreground callbacks');
        _executeCallbacks(_foregroundCallbacks, 'onForeground');
        break;

      case AppLifecycleState.inactive:
        clog('🟡 App INACTIVE - Running inactive callbacks');
        _executeCallbacks(_inactiveCallbacks, 'onInactive');
        break;

      case AppLifecycleState.paused:
        clog('🔴 App PAUSED - Running background callbacks');
        _executeCallbacks(_backgroundCallbacks, 'onBackground');
        break;

      case AppLifecycleState.detached:
        clog('⚫ App DETACHED - Running detached callbacks');
        _executeCallbacks(_detachedCallbacks, 'onDetached');
        break;

      case AppLifecycleState.hidden:
        clog('🔵 App HIDDEN - Running hidden callbacks');
        _executeCallbacks(_hiddenCallbacks, 'onHidden');
        break;
    }
  }

  void _executeCallbacks(List<VoidCallback> callbacks, String stateName) {
    for (var callback in callbacks) {
      try {
        callback();
      } catch (e, s) {
        clog('Terjadi masalah pada Callback saat aplikasi dalam kondisi $stateName: $e\n$s');
      }
    }
  }
}