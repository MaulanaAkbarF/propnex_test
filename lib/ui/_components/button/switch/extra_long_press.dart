import 'package:flutter/material.dart';

import 'counter_tap_detector.dart';

export 'counter_tap_detector.dart';

/// Class ini dipertahankan untuk kompatibilitas.
/// Metode pengaktifan dev mode telah diubah dari long press menjadi counter tap 30x menggunakan [CounterTapDetector].
class ExtraLongPressDetector extends StatelessWidget {
  final Widget child;
  final Duration? duration;
  final VoidCallback onLongPress;
  final int requiredTaps;

  const ExtraLongPressDetector({
    super.key,
    required this.child,
    this.duration,
    required this.onLongPress,
    this.requiredTaps = 30,
  });

  @override
  Widget build(BuildContext context) {
    return CounterTapDetector(
      requiredTaps: requiredTaps,
      onTap: onLongPress,
      child: child,
    );
  }
}