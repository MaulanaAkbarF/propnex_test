import 'package:flutter/material.dart';

import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';

class LabelRequired extends StatelessWidget {
  const LabelRequired({
    super.key,
    required this.title,
    this.showRequired,
    this.style,
    this.maxLines,
  });

  final String title;
  final bool? showRequired;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: RichText(
        overflow: TextOverflow.ellipsis,
        maxLines: maxLines ?? 2,
        textAlign: TextAlign.start,
        text: TextSpan(
          children: <InlineSpan>[
            TextSpan(text: title, style: style ?? TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context), fontWeight: FontWeight.w600)),
            const WidgetSpan(child: SizedBox(width: 2)),
            if (showRequired == null || showRequired!) TextSpan(text: '*', style: TextStyles.medium(context).copyWith(color: ThemeColors.red(context))),
          ],
        ),
      ),
    );
  }
}
