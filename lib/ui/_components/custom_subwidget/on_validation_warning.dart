import 'package:flutter/material.dart';

import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../custom_text/custom_text.dart';

/// Widget yang dipanggil ketika terdapat peringatan validasi pada Widget
/// yang menggunakan validator (seperti RegularTextField/AnimateTextField,
/// CustomDropdown, CustomExpansionTiles dll)
class OnValidationWarning extends StatelessWidget {
  const OnValidationWarning({
    super.key,
    required this.form,
    required this.message,
    this.paddingTop,
    this.paddingHorizontal,
  });

  final FormFieldState form;
  final String message;
  final double? paddingTop;
  final double? paddingHorizontal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(paddingHorizontal ?? 0, paddingTop ?? 2, paddingHorizontal ?? 0, 0),
      child: Row(
        children: [
          Icon(Icons.error, size: 16, color: ThemeColors.red(context)),
          const SizedBox(width: 3),
          Expanded(child: CText(text: message, style: TextStyles.medium(context).copyWith(color: ThemeColors.danger(context)))),
        ],
      ),
    );
  }
}
