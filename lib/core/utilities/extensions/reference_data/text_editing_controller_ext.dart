import 'package:flutter/material.dart';

import '../../functions/convert_response_func.dart';

extension TextEditingControllerExtension on TextEditingController {
  /// Mendapatkan nilai numerik tanpa pemisah ribuan
  int get removeThousandToInt {
    String cleanText = text.trim().replaceAll('.', '');
    return funcResponseToInt(cleanText);
  }

  /// Mendapatkan nilai numerik sebagai String tanpa pemisah ribuan
  String get removeThousandToString => text.trim().replaceAll('.', '');
}