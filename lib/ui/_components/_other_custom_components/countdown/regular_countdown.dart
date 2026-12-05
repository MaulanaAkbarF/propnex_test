import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/state_management/providers/_utilities/ntp_provider.dart';
import '../../../../../core/utilities/functions/date_and_time_func.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../custom_text/custom_text.dart';

class CountdownFromNow extends StatefulWidget {
  final DateTime time;
  final int? secondsCounted;
  final bool? useNtp;
  final TextStyle? textStyle;
  final VoidCallback onTimeout;

  const CountdownFromNow({
    super.key,
    required this.time,
    this.secondsCounted,
    this.useNtp,
    required this.onTimeout,
    this.textStyle,
  });

  @override
  State<CountdownFromNow> createState() => _CountdownFromNowState();
}

class _CountdownFromNowState extends State<CountdownFromNow> {
  Duration countdown = Duration.zero;
  Timer? _debounceTimer;
  bool usingNtp = false;

  @override
  void initState() {
    super.initState();
    if ((widget.useNtp != null) && widget.useNtp!) {
      usingNtp = true;
      NtpProvider.read(context).startTimer();
    }

    final targetTime = widget.time.add(Duration(seconds: widget.secondsCounted ?? 300));
    countdown = targetTime.difference(DateTime.now());
    _debounceTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      final now = usingNtp ? await NtpProvider.realtimeDatetime(context) : DateTime.now();
      if (!mounted) return;

      setState(() {
        countdown = targetTime.difference(now);
        if (countdown.inSeconds <= 0) {
          countdown = Duration.zero;
          _debounceTimer?.cancel();
          widget.onTimeout();
          if (usingNtp) NtpProvider.read(context).stopTimer();
        }
      });
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final secondsToShow = countdown.inSeconds < 0 ? 0 : countdown.inSeconds;
    return CText(
      text: formattedToCountdownTime(secondsToShow).$1,
      maxLines: 1,
      style: widget.textStyle ?? TextStyles.semiMedium(context).copyWith(
        color: ThemeColors.danger(context),
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

// String formattedPrecisionCountdown(int milliseconds) {
//   final totalSeconds = (milliseconds / 1000).floor();
//   final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
//   final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
//   final millis = ((milliseconds % 1000) ~/ 10).toString().padLeft(2, '0');
//   return '$minutes:$seconds.$millis';
// }