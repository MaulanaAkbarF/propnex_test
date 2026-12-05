import 'package:flutter/material.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../theme_configs/textstyles.dart';
import '../../theme_configs/themecolors.dart';
import '../add_logs_func.dart';
import '../convert_func/convert_global_func.dart';
import '../logger_func.dart';

class PhoneNumberDetector {
  static final List<RegExp> phonePatterns = [
    RegExp(r'(\+?62|0)[0-9]{9,13}'),
    RegExp(r'(\+?62|0)[\s\-.]*[0-9]{3}[\s\-.]*[0-9]{4}[\s\-\.]*[0-9]{4}'),
    RegExp(r'08[\d\s\.\-\(\)]{8,15}'),
    RegExp(r'[0oO][8bB][\d\s\.\-\(\)oOlLiI]{8,15}', caseSensitive: false),
    RegExp(r'\+?\d{1,4}[\s\-\.]?\(?\d{1,4}\)?[\s\-\.]?\d{1,4}[\s\-\.]?\d{1,4}[\s\-\.]?\d{1,9}'),
    RegExp(r'\d{10,15}'),
  ];

  static List<String> detect(String text) {
    final matches = <String>{};
    for (final pattern in phonePatterns) {
      pattern.allMatches(text).forEach((match) {
        matches.add(match.group(0)!);
      });
    }
    return matches.toList();
  }
}

class PhoneHeuristicValidator {
  static bool isValidPhoneFormat(String text) {
    final cleaned = text
      .replaceAll(RegExp(r'[\.\-\s\(\)]'), '')
      .replaceAll('o', '0')
      .replaceAll('O', '0')
      .replaceAll('l', '1')
      .replaceAll('I', '1');

    if (cleaned.length < 10 || cleaned.length > 15) return false;

    final digitCount = cleaned.replaceAll(RegExp(r'[^0-9]'), '').length;
    if (digitCount < 8) return false;

    final startsWithValid =
      cleaned.startsWith('0') ||
        cleaned.startsWith('+62') ||
        cleaned.startsWith('62') ||
        cleaned.startsWith('+');

    return startsWithValid || digitCount >= 10;
  }
}

class SmartPhoneObfuscator {
  String processMessage(String? message, [bool pure = false]) {
    try {
      final detected = PhoneNumberDetector.detect(message ?? 'unknown');
      String result = message ?? 'unknown';
      detected.sort((a, b) => b.length.compareTo(a.length));
      for (final phone in detected) {
        if (PhoneHeuristicValidator.isValidPhoneFormat(phone)) {
          final obfuscated = obfuscatePhone(phone);
          result = result.replaceAll(phone, obfuscated);
        }
      }

      return pure == true ? result : replaceSpesificObfuscation(result);
    } catch (e, s) {
      clog('Terjadi masalah saat SmartPhoneObfuscator.processMessage: $e\n$s');
      addLogApp(
        level: ListLogAppLevel.critical.level,
        title: e.toString(),
        logs: s.toString(),
      );
      return message ?? 'unknown';
    }
  }

  String obfuscatePhone(String phone) {
    if (phone.length < 4) return '***';
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final digitsOnly = cleaned.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length < 4) return '***';

    final visibleDigits = digitsOnly.substring(digitsOnly.length - 4);
    final hiddenDigits = '*' * (digitsOnly.length - visibleDigits.length);
    return '$hiddenDigits$visibleDigits';
  }
}

String replaceSpesificObfuscation(String mlResult) {
  if (mlResult.contains("***-***")) {
    return mlResult.replaceAll("***-***", "****");
  }

  for (final index in convertToCountryDataModel()) {
    // clog("CHECKING DIAL CODE: ${index.dialCode.replaceAll("+", "")}");
    if (mlResult.startsWith(index.dialCode.replaceAll("+", ""))) {
      mlResult = mlResult.substring(index.dialCode.replaceAll("+", "").length).trim();
      if (mlResult.length > 8) {
        final hiddenDigits = '*' * (mlResult.length - 4);
        return "$hiddenDigits${mlResult.substring(mlResult.length - 4)}";
      }
      break;
    }
  }

  return mlResult;
}

Widget deleteOtpDescription(BuildContext context, String text, {required String obfuscatedPhoneNumber}) {
  final baseStyle = TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context));
  final phoneStyle = baseStyle.copyWith(fontWeight: FontWeight.bold);
  return RichText(
    text: TextSpan(
      style: baseStyle,
      children: [
        TextSpan(
          text: text,
        ),
        ...phoneNumberMaskSpans(obfuscatedPhoneNumber, style: phoneStyle),
        const TextSpan(text: "."),
      ],
    ),
  );
}

List<InlineSpan> phoneNumberMaskSpans(String value, {required TextStyle style}) {
  final List<InlineSpan> spans = [];
  final RegExp regex = RegExp(r'(\*+|[^\*]+)');
  final matches = regex.allMatches(value);

  for (final match in matches) {
    final str = match.group(0)!;
    if (str.startsWith('*')) {
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Text(
            str,
            style: style,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
          ),
        ),
      );
    } else {
      spans.add(TextSpan(text: str, style: style));
    }
  }

  return spans;
}

Widget buildObfuscatedPhoneWidget(
  String value,
  {
    required TextStyle style,
    TextAlign align = TextAlign.start,
  }
) {
  return RichText(
    textAlign: align,
    text: TextSpan(
      style: style,
      children: phoneNumberMaskSpans(value, style: style),
    ),
  );
}

final initializeAndTestCasesPhoneObfuscation = [
  'Hubungi saya di 0812-3456-7890',
  // 'Nomor saya 08l2345o6789',
  // 'Ini punya saya O82I4I3SO672',
  // 'WA: +62 812 3456 7890',
  // 'CP: 0812.3456.7890',
  // 'Jangan telepon 0123-456-789',
  // 'Kabarin saya di kosong lapan dua satupatsatu tiga lima puluh namtujuh dua',
];