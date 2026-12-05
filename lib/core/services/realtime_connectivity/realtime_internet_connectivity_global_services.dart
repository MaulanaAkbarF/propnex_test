import 'dart:async';

import '../../utilities/functions/logger_func.dart';
import 'realtime_internet_connectivity_observer.dart';

Future<void> handleInternetStatusChanged({
  required InternetStatusState state,
  required InternetStatusState? previousState,
  required InternetConnectionStatus newStatus,
  required double latencyMs,
  required double packetLossRate,
  void Function(InternetConnectionStatus status)? onDisconnected,
  void Function(InternetConnectionStatus status)? onReconnected,
  void Function(InternetConnectionStatus status)? onWeakSignal,
  void Function(InternetConnectionStatus status)? onPacketLoss,
}) async {
  switch (state) {
    case InternetStatusState.disconnected:
      onDisconnected?.call(newStatus);
      clog('🔴 // Tidak ada koneksi internet aktif');
      break;
    case InternetStatusState.reconnected:
      onReconnected?.call(newStatus);
      clog('🟢 /// Terhubung kembali');
      break;
    case InternetStatusState.weakSignal:
      onWeakSignal?.call(newStatus);
      clog('🟡 // Sinyal lemah (${latencyMs.toStringAsFixed(0)} ms)');
      break;
    case InternetStatusState.packetLoss:
      onPacketLoss?.call(newStatus);
      clog('🟡 /// Koneksi terputus-putus (${packetLossRate.toStringAsFixed(0)}% packet loss)');
      break;
    case InternetStatusState.connected:
      clog('🟢 // Terhubung');
      if (previousState == InternetStatusState.disconnected) {
        onReconnected?.call(newStatus);
        clog('🟢 //// Terhubung kembali');
      }
      break;
  }
}