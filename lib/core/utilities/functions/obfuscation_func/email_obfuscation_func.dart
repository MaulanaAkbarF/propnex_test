import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../add_logs_func.dart';
import '../logger_func.dart';

class EmailDetector {
  static final List<RegExp> emailPatterns = [
    RegExp(r'[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}'),
    RegExp(r'[a-zA-Z0-9._%+\-]+\s*@\s*[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}'),
    RegExp(r'[a-zA-Z0-9._%+\-]+\s+at\s+[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}', caseSensitive: false),
    RegExp(r'[a-zA-Z0-9._%+\-]+\s*[\(\[]\s*at\s*[\)\]]\s*[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}', caseSensitive: false),
  ];

  static List<String> detect(String text) {
    final matches = <String>{};
    for (final pattern in emailPatterns) {
      pattern.allMatches(text).forEach((match) {
        matches.add(match.group(0)!);
      });
    }
    return matches.toList();
  }
}

class EmailHeuristicValidator {
  static bool isValidEmailFormat(String text) {
    final normalized = text
        .replaceAll(RegExp(r'\s*[\(\[]\s*at\s*[\)\]]\s*', caseSensitive: false), '@')
        .replaceAll(RegExp(r'\s+at\s+', caseSensitive: false), '@')
        .replaceAll(RegExp(r'\s*@\s*'), '@')
        .trim();

    if ('@'.allMatches(normalized).length != 1) return false;

    final parts = normalized.split('@');
    if (parts.length != 2) return false;

    final local = parts[0];
    final domain = parts[1];

    if (local.isEmpty) return false;
    if (!domain.contains('.')) return false;

    final domainParts = domain.split('.');
    if (domainParts.last.length < 2) return false;
    if (local.contains(' ') || domain.contains(' ')) return false;

    return true;
  }
}

class SmartEmailObfuscator {
  String processMessage(String? message, [bool pure = false]) {
    try {
      final detected = EmailDetector.detect(message ?? 'unknown');
      String result = message ?? 'unknown';

      detected.sort((a, b) => b.length.compareTo(a.length));
      for (final email in detected) {
        if (EmailHeuristicValidator.isValidEmailFormat(email)) {
          final obfuscated = obfuscateEmail(email);
          result = result.replaceAll(email, obfuscated);
        }
      }

      return result;
    } catch (e, s) {
      clog('Terjadi masalah saat SmartEmailObfuscator.processMessage: $e\n$s');
      addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      return message ?? 'unknown';
    }
  }

  String obfuscateEmail(String email) {
    final normalized = email
        .replaceAll(RegExp(r'\s*[\(\[]\s*at\s*[\)\]]\s*', caseSensitive: false), '@')
        .replaceAll(RegExp(r'\s+at\s+', caseSensitive: false), '@')
        .replaceAll(RegExp(r'\s*@\s*'), '@')
        .trim();

    final atIndex = normalized.indexOf('@');
    if (atIndex == -1) return '***@***.***';

    final local = normalized.substring(0, atIndex);
    final domain = normalized.substring(atIndex);

    final obfuscatedLocal = _obfuscateLocal(local);
    return '$obfuscatedLocal$domain';
  }

  String _obfuscateLocal(String local) {
    if (local.isEmpty) return '*';
    if (local.length == 1) return local;
    if (local.length == 2) return '${local[0]}*';

    final first = local[0];
    final last = local[local.length - 1];
    final stars = '*' * (local.length - 2);

    return '$first$stars$last';
  }
}