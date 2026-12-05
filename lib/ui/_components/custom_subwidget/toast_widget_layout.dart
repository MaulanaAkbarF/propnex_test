import 'package:flutter/material.dart';

import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';

class ToastWidgetLayout extends StatelessWidget {
  const ToastWidgetLayout({
    super.key,
    required this.title,
    required this.description,
    this.backgroundColor,
  });

  final String title;
  final String description;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(paddingMid),
      child: Container(
        padding: EdgeInsets.all(paddingMid),
        decoration: BoxDecoration(color: backgroundColor ?? ThemeColors.greyLowContrast(context), borderRadius: BorderRadius.circular(radiusSquare)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: ThemeColors.surface(context), size: iconBtnMid),
            RowDivider(),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CText(text: title, maxLines: 2, style: TextStyles.semiLarge(context).copyWith(fontWeight: FontWeight.bold)),
                  CText(text: description, maxLines: 4)
                ],
              ),
            ),
            // Icon(Icons.cancel, color: ThemeColors.surface(context), size: iconBtnMid),
          ],
        ),
      ),
    );
  }
}
