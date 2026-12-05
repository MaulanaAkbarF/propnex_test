import 'package:intl/intl.dart' as intl;

extension IntManipulator on int {
  /// Mengubah ukuran file menjadi format Bit
  String get readAsBit {
    final bits = this * 8;
    if (bits < 1000) return '$bits Bit';
    if (bits < 1000 * 1000) return '${(bits / 1000).toStringAsFixed(1)} Kbit';
    if (bits < 1000 * 1000 * 1000) return '${(bits / (1000 * 1000)).toStringAsFixed(1)} Mbit';
    return '${(bits / (1000 * 1000 * 1000)).toStringAsFixed(1)} Gbit';
  }

  /// Mengubah ukuran file menjadi format Byte
  String get readAsByte {
    if (this < 1024) return '$this B';
    if (this < 1024 * 1024) return '${(this / 1024).toStringAsFixed(1)} KB';
    if (this < 1024 * 1024 * 1024) return '${(this / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(this / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  String formatWithUnit(String? unit) {
    double number = toDouble();
    String formatted;
    switch (unit) {
      case 'Rp':
        formatted = intl.NumberFormat('#,###', 'id_ID').format(number.round());
        break;
      default:
        formatted = intl.NumberFormat('#,###.00', 'id_ID').format(number);
    }

    if (unit != null) return '$unit $formatted';
    return formatted;
  }

  int get downToMinutesOrSeconds => this * 60;

  int get downToHours => this * 24;

  int get upToHoursOrMinutes {
    if (this < 60) return 0;
    return this ~/ 60;
  }

  int get upToDays {
    if (this < 24) return 0;
    return this ~/ 24;
  }
}