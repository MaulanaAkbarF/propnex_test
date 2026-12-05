import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/utilities/functions/logger_func.dart';

class CounterTapDetector extends StatefulWidget {
  final Widget child;
  final int requiredTaps;
  final Duration resetDuration;
  final VoidCallback onTap;
  final HitTestBehavior behavior;

  const CounterTapDetector({
    super.key,
    required this.child,
    this.requiredTaps = 30,
    this.resetDuration = const Duration(seconds: 5),
    required this.onTap,
    this.behavior = HitTestBehavior.translucent,
  });

  @override
  State<CounterTapDetector> createState() => _CounterTapDetectorState();
}

class _CounterTapDetectorState extends State<CounterTapDetector> {
  int _counter = 0;
  Timer? _timer;
  DateTime? _lastTap;

  void _handleTap() {
    final now = DateTime.now();
    if (_lastTap != null && now.difference(_lastTap!) < const Duration(milliseconds: 40)) {
      return;
    }
    _lastTap = now;

    _timer?.cancel();
    _counter++;
    clog("CounterTapDetector: tap $_counter/${widget.requiredTaps}");

    if (_counter >= widget.requiredTaps) {
      _counter = 0;
      widget.onTap();
    } else {
      _timer = Timer(widget.resetDuration, () {
        _counter = 0;
        clog("CounterTapDetector: RESET");
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: widget.behavior,
      onPointerDown: (_) => _handleTap(),
      child: widget.child,
    );
  }
}
