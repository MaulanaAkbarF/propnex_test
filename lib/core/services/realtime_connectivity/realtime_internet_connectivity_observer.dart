import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../utilities/functions/add_logs_func.dart';
import '../../utilities/functions/logger_func.dart';
import 'realtime_internet_connectivity_global_services.dart';

enum InternetStatusState { connected, reconnected, weakSignal, packetLoss, disconnected}

/// Target host & port untuk pengujian probe koneksi internet (default: DNS publik port 53)
class HostPortProbe {
  final String host;
  final int port;

  const HostPortProbe(this.host, [this.port = 53]);

  @override
  String toString() => '$host:$port';
}

class InternetConnectionStatus {
  final InternetStatusState state;
  final double latencyMs;
  final double packetLossRate;
  final List<ConnectivityResult> connectionTypes;
  final InternetStatusState? previousState;
  final DateTime timestamp;

  const InternetConnectionStatus({
    required this.state,
    required this.latencyMs,
    required this.packetLossRate,
    required this.connectionTypes,
    this.previousState,
    required this.timestamp,
  });

  /// Mengembalikan true jika pengguna memiliki koneksi internet aktif (meskipun sinyal lemah / packet loss)
  bool get isOnline =>
      state == InternetStatusState.connected ||
      state == InternetStatusState.reconnected ||
      state == InternetStatusState.weakSignal ||
      state == InternetStatusState.packetLoss;
  bool get isDisconnected => state == InternetStatusState.disconnected;
  bool get isWeakSignal => state == InternetStatusState.weakSignal;
  bool get isPacketLoss => state == InternetStatusState.packetLoss;
  bool get isReconnected => state == InternetStatusState.reconnected;

  String get stateNameIndonesian {
    switch (state) {
      case InternetStatusState.connected: return 'Terhubung Stabil';
      case InternetStatusState.reconnected: return 'Terhubung Kembali';
      case InternetStatusState.weakSignal: return 'Sinyal Lemah (Latensi Tinggi)';
      case InternetStatusState.packetLoss: return 'Koneksi Terputus-putus (Packet Loss)';
      case InternetStatusState.disconnected: return 'Tidak Ada Koneksi Internet';
    }
  }

  @override
  String toString() => 'InternetConnectionStatus(state: $state, latency: ${latencyMs.toStringAsFixed(1)}ms, loss: ${packetLossRate.toStringAsFixed(1)}%, types: $connectionTypes)';
}

class RealtimeInternetConnectivityObserver {
  static RealtimeInternetConnectivityObserver? _instance;

  static RealtimeInternetConnectivityObserver get instance => _instance ??= RealtimeInternetConnectivityObserver._();

  RealtimeInternetConnectivityObserver._();

  factory RealtimeInternetConnectivityObserver.createCustom({
    Duration checkInterval = const Duration(seconds: 5),
    Duration probeTimeout = const Duration(milliseconds: 2000),
    double weakLatencyThresholdMs = 600.0,
    double packetLossThresholdPercent = 25.0,
    List<HostPortProbe>? probeTargets,
    bool enableGlobalToast = true,
  }) {
    return RealtimeInternetConnectivityObserver._custom(
      checkInterval: checkInterval,
      probeTimeout: probeTimeout,
      weakLatencyThresholdMs: weakLatencyThresholdMs,
      packetLossThresholdPercent: packetLossThresholdPercent,
      probeTargets: probeTargets,
      enableGlobalToast: enableGlobalToast,
    );
  }

  RealtimeInternetConnectivityObserver._custom({
    this._checkInterval = const Duration(seconds: 5),
    this._probeTimeout = const Duration(milliseconds: 2000),
    this._weakLatencyThresholdMs = 600.0,
    this._packetLossThresholdPercent = 25.0,
    List<HostPortProbe>? probeTargets,
    this.enableGlobalToast = true,
  })  : _probeTargets = probeTargets ?? _defaultTargets;

  static const List<HostPortProbe> _defaultTargets = [
    HostPortProbe('1.1.1.1', 53), // Cloudflare Primary
    HostPortProbe('8.8.8.8', 53), // Google Primary
    HostPortProbe('1.0.0.1', 53), // Cloudflare Secondary
    HostPortProbe('8.8.4.4', 53), // Google Secondary
  ];

  Duration _checkInterval = const Duration(seconds: 5);
  Duration _probeTimeout = const Duration(milliseconds: 2000);
  double _weakLatencyThresholdMs = 600.0;
  double _packetLossThresholdPercent = 25.0;
  List<HostPortProbe> _probeTargets = _defaultTargets;

  bool enableGlobalToast = true;

  String Function(InternetConnectionStatus status)? customToastTextBuilder;

  final StreamController<InternetConnectionStatus> _statusStreamController = StreamController<InternetConnectionStatus>.broadcast();
  final ValueNotifier<InternetConnectionStatus?> _statusNotifier = ValueNotifier<InternetConnectionStatus?>(null);

  void Function(InternetConnectionStatus status)? onDisconnected;
  void Function(InternetConnectionStatus status)? onReconnected;
  void Function(InternetConnectionStatus status)? onWeakSignal;
  void Function(InternetConnectionStatus status)? onPacketLoss;
  void Function(InternetConnectionStatus status)? onStatusChanged;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _timer;
  Timer? _debounceTimer;
  bool _isChecking = false;
  bool _isInitialized = false;
  InternetConnectionStatus? _currentStatus;
  List<ConnectivityResult> _currentConnectivityResults = [ConnectivityResult.none];

  Stream<InternetConnectionStatus> get onStatusChangedStream => _statusStreamController.stream;
  ValueListenable<InternetConnectionStatus?> get statusNotifier => _statusNotifier;
  InternetConnectionStatus? get currentStatus => _currentStatus;
  bool get isInitialized => _isInitialized;

  Future<void> initialize({
    Duration checkInterval = const Duration(seconds: 5),
    Duration probeTimeout = const Duration(milliseconds: 2000),
    double weakLatencyThresholdMs = 600.0,
    double packetLossThresholdPercent = 25.0,
    List<HostPortProbe>? probeTargets,
    bool autoStartCheck = true,
    bool enableGlobalToast = true,
    String Function(InternetConnectionStatus status)? customToastTextBuilder,
  }) async {
    if (_isInitialized) return;
    _isInitialized = true;

    _checkInterval = checkInterval;
    _probeTimeout = probeTimeout;
    _weakLatencyThresholdMs = weakLatencyThresholdMs;
    _packetLossThresholdPercent = packetLossThresholdPercent;
    this.enableGlobalToast = enableGlobalToast;
    this.customToastTextBuilder = customToastTextBuilder;

    if (probeTargets != null && probeTargets.isNotEmpty) {
      _probeTargets = probeTargets;
    }

    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
      _currentConnectivityResults = results;
      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
        await checkNow();
      });
    });

    try {
      _currentConnectivityResults = await Connectivity().checkConnectivity().timeout(Duration(seconds: 3));
    } catch (e, s) {
      clog('Gagal mendapatkan jenis konektivitas awal: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: 'Realtime Connectivity', logs: '$e\n$s');
    }

    if (autoStartCheck) {
      await checkNow();
      _startTimer();
    }
    clog('✅ RealtimeInternetConnectivityObserver initialized');
  }

  Future<InternetConnectionStatus> checkNow() async {
    if (_isChecking) _currentStatus ?? _createDefaultDisconnectedStatus();
    _isChecking = true;

    try {
      if (_currentConnectivityResults.contains(ConnectivityResult.none) || _currentConnectivityResults.isEmpty) {
        return _updateStatus(state: InternetStatusState.disconnected, latencyMs: 0.0, packetLossRate: 100.0);
      }

      int successCount = 0;
      double totalLatency = 0.0;
      final totalProbes = _probeTargets.length;

      final futures = _probeTargets.map((target) => _probeHost(target, _probeTimeout).timeout(Duration(seconds: 5))).toList();
      final results = await Future.wait(futures);

      for (final latency in results) {
        if (latency != null) {
          successCount++;
          totalLatency += latency;
        }
      }

      final failedCount = totalProbes - successCount;
      final packetLossRate = totalProbes > 0 ? (failedCount / totalProbes) * 100.0 : 100.0;
      final avgLatency = successCount > 0 ? (totalLatency / successCount) : 0.0;

      InternetStatusState newState;

      if (successCount == 0) {
        newState = InternetStatusState.disconnected;
      } else if (packetLossRate >= _packetLossThresholdPercent) {
        newState = InternetStatusState.packetLoss;
      } else if (avgLatency >= _weakLatencyThresholdMs) {
        newState = InternetStatusState.weakSignal;
      } else {
        final prev = _currentStatus?.state;
        if (prev == InternetStatusState.disconnected) {
          newState = InternetStatusState.reconnected;
        } else {
          newState = InternetStatusState.connected;
        }
      }

      return _updateStatus(
        state: newState,
        latencyMs: avgLatency,
        packetLossRate: packetLossRate,
      );
    } catch (e, s) {
      clog('Terjadi kesalahan saat memproses probe koneksi internet: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: 'Realtime Connectivity', logs: '$e\n$s');
      return _updateStatus(
        state: InternetStatusState.disconnected,
        latencyMs: 0.0,
        packetLossRate: 100.0,
      );
    } finally {
      _isChecking = false;
    }
  }

  Future<double?> _probeHost(HostPortProbe target, Duration timeout) async {
    final stopwatch = Stopwatch()..start();
    Socket? socket;
    try {
      socket = await Socket.connect(
        target.host,
        target.port,
        timeout: timeout,
      );
      stopwatch.stop();
      return stopwatch.elapsedMilliseconds.toDouble();
    } catch (_) {
      return null;
    } finally {
      socket?.destroy();
    }
  }

  InternetConnectionStatus _updateStatus({
    required InternetStatusState state,
    required double latencyMs,
    required double packetLossRate,
  }) {
    final previousState = _currentStatus?.state;

    final newStatus = InternetConnectionStatus(
      state: state,
      latencyMs: latencyMs,
      packetLossRate: packetLossRate,
      connectionTypes: List.from(_currentConnectivityResults),
      previousState: previousState,
      timestamp: DateTime.now(),
    );

    _currentStatus = newStatus;
    _statusNotifier.value = newStatus;

    if (!_statusStreamController.isClosed) {
      _statusStreamController.add(newStatus);
    }

    onStatusChanged?.call(newStatus);

    if (previousState != state) {
      handleInternetStatusChanged(
        state: state,
        previousState: previousState,
        newStatus: newStatus,
        latencyMs: latencyMs,
        packetLossRate: packetLossRate,
        onDisconnected: onDisconnected,
        onReconnected: onReconnected,
        onWeakSignal: onWeakSignal,
        onPacketLoss: onPacketLoss,
      );
    }

    return newStatus;
  }

  InternetConnectionStatus _createDefaultDisconnectedStatus() {
    return InternetConnectionStatus(
      state: InternetStatusState.disconnected,
      latencyMs: 0.0,
      packetLossRate: 100.0,
      connectionTypes: const [ConnectivityResult.none],
      timestamp: DateTime.now(),
    );
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_checkInterval, (_) => checkNow());
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }

  void resume() {
    _startTimer();
  }

  void dispose() {
    pause();
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    _statusStreamController.close();
    _statusNotifier.dispose();
    _isInitialized = false;
    _instance = null;
  }
}
