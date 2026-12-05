import 'package:flutter/material.dart';

import '../../../core/constant_values/constant_int_and_double.dart';
import '../custom_text/custom_text.dart';

/// Widget untuk menampilkan item-item dari Popup Menu Button
PopupMenuItem popupMenuItem(BuildContext context, String value, String title, IconData iconData, Color color, {double? height}) {
  return PopupMenuItem<String>(
    value: value,
    height: height ?? 36,
    child: Row(
      children: [
        Icon(iconData, size: iconBtnSmall, color: color),
        SizedBox(width: spaceNear),
        CText(text: title),
      ],
    ),
  );
}
