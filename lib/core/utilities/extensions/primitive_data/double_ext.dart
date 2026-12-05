import 'dart:math';

extension DoubleManipulator on double {
  double toDesimal(int digit) => (this * pow(10, digit)).round() / pow(10, digit);

  double get toOneDecimal => toDesimal(1);
  double get toTwoDecimal => toDesimal(2);
  double get toThreeDecimal => toDesimal(3);
  double get toFourDecimal => toDesimal(4);
  double get toFiveDecimal => toDesimal(5);

  String get toOneDecimalString => toStringAsFixed(1);
  String get toTwoDecimalString => toStringAsFixed(2);
  String get toThreeDecimalString => toStringAsFixed(3);
  String get toFourDecimalString => toStringAsFixed(4);
  String get toFiveDecimalString => toStringAsFixed(5);

  double get meterToKilometer => this / 1000.0;
  double get meterToKilometerLimited => double.parse((this / 1000.0).toStringAsFixed(2));

  /// Setiap tambahan 64MB RAM = +1 FPS
  int get getMarkerDynamicMovement => (this / 64).clamp(5, 120).toInt();
}