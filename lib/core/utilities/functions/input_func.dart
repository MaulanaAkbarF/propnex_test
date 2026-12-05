import 'dart:math';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;

final decimalPattern = intl.NumberFormat.decimalPattern();

String inputPriceWithFormat(String? unit, String value, {bool? removeUnit, bool? showMines}) {
  double number = double.tryParse(value) ?? 0.0;

  if (number > 999999999999999) number = 999999999999999;
  String formatted;
  switch (unit) {
    case 'Rp':
      formatted = intl.NumberFormat('#,###', 'id_ID').format(number.round());
      break;
    default:
      formatted = intl.NumberFormat('#,###.00', 'id_ID').format(number);
  }

  if (unit != null && showMines != null && showMines == true) return '-$unit$formatted';
  if (unit != null && removeUnit == null || unit != null && removeUnit == false) return '$unit$formatted';
  return formatted;
}

String formattedCurrency(double value, {String? locale, String? unit, int? decimal}){
  return intl.NumberFormat.currency(locale: locale ?? 'id_ID', symbol: unit ?? 'Rp', decimalDigits: decimal ?? 0).format(value);
}

double convertCurrencyToInt(String? unit, String value) {
  double number = double.tryParse(value) ?? 0.0;
  if (number > 999999999999999) number = 999999999999999;
  return number;
}

String generateRandomString(int length) {
  const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  return List.generate(length, (index) => chars[Random.secure().nextInt(chars.length)]).join();
}

int generateRandomInt(int min, int max) {
  return min + Random.secure().nextInt(max - min + 1);
}

double generateRandomFloat(double min, double max) {
  return min + Random.secure().nextDouble() * (max - min);
}

T? getOneRandomValue<T>(List<T> listData) {
  if (listData.isNotEmpty) return listData[Random().nextInt(listData.length)];
  return null;
}

String getOneRandomString(List<String> listString) {
  if (listString.isNotEmpty) return listString[Random().nextInt(listString.length)];
  return 'List Kosong!';
}

int getOneRandomInt(List<int> listInteger) {
  if (listInteger.isNotEmpty) return listInteger[Random().nextInt(listInteger.length)];
  return 0;
}

double getOneRandomDouble(List<double> listDouble) {
  if (listDouble.isNotEmpty) return listDouble[Random().nextInt(listDouble.length)];
  return 0.0;
}

/// ---

class DecimalTextInputFormatter extends TextInputFormatter {
  DecimalTextInputFormatter({required this.decimalRange}) : assert(decimalRange > 0);

  final int decimalRange;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (!_isValidInput(newValue.text)) return oldValue;

    if (newValue.text.contains('.')) {
      var parts = newValue.text.split('.');
      if (parts.length > 2) return oldValue;
      if (parts[1].length > decimalRange) return oldValue;
    }

    return newValue;
  }

  bool _isValidInput(String value) {
    return RegExp(r'^[0-9]*\.?[0-9]*$').hasMatch(value);
  }
}

/// Formatter untuk menampilkan angka dengan pemisah ribuan (titik)
/// Tampilan: 30.000, Value: 30000
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;

    bool isDeleting = newValue.text.length < oldValue.text.length;
    String oldTextClean = oldValue.text.replaceAll('.', '');
    String newText = newValue.text.replaceAll('.', '');

    if (int.tryParse(newText) == null) return oldValue;

    String formatted = _formatWithThousandsSeparator(newText);
    int selectionIndex = newValue.selection.end;
    if (isDeleting) {
      selectionIndex = _getFormattedPosition(formatted, _countDigitsBeforePosition(oldValue.text, oldValue.selection.end) - oldTextClean.length - newText.length);
    } else {
      selectionIndex = _getFormattedPosition(formatted, _countDigitsBeforePosition(newValue.text, newValue.selection.end));
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: selectionIndex.clamp(0, formatted.length),
      ),
    );
  }

  /// Menghitung jumlah digit (bukan titik) sebelum posisi tertentu
  int _countDigitsBeforePosition(String text, int position) {
    int digitCount = 0;
    for (int i = 0; i < position && i < text.length; i++) {
      if (text[i] != '.') {
        digitCount++;
      }
    }
    return digitCount;
  }

  /// Mendapatkan posisi di text terformat berdasarkan posisi digit
  int _getFormattedPosition(String formattedText, int digitPosition) {
    int currentDigitCount = 0;
    for (int i = 0; i < formattedText.length; i++) {
      if (formattedText[i] != '.') {
        if (currentDigitCount == digitPosition) {
          return i;
        }
        currentDigitCount++;
      }
    }
    return formattedText.length;
  }

  /// Memformat string angka dengan pemisah ribuan
  String _formatWithThousandsSeparator(String value) {
    if (value.isEmpty) return '';
    String reversed = value.split('').reversed.join('');
    String formatted = '';
    for (int i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) {
        formatted += '.';
      }
      formatted += reversed[i];
    }
    return formatted.split('').reversed.join('');
  }
}