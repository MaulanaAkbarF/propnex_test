import 'dart:convert';

import '../../functions/logger_func.dart';

extension MapTypeDataExt on Map<String, dynamic> {

  /// Mengubah String json satu baris menjadi sebuah String dengan tampilan format JSON
  String get toJsonStyle {
    try {
      return JsonEncoder.withIndent("   ").convert(this);
    } catch (e, s) {
      clog('Gagal memparse ke format JSON!. \n$e\n$s');
      return toString();
    }
  }
}