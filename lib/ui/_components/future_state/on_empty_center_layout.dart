import 'package:flutter/material.dart';

import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../../ui/_components/media/media_widgets.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';

class OnEmptyCenterLayout extends StatelessWidget {
  const OnEmptyCenterLayout({
    super.key,
    required this.path,
    required this.title,
    required this.description,
    this.padding,
  });

  final String path;
  final String title;
  final String description;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Padding(
        padding: padding ?? const EdgeInsets.all(paddingVeryFar),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            loadImageAssetSVG(path: path, width: getMediaQueryWidth(context) * .4, height: getMediaQueryWidth(context) * .4),
            ColumnDivider(),
            CText(text: title, align: TextAlign.center, style: TextStyles.large(context).copyWith(color: ThemeColors.primary(context), fontWeight: FontWeight.bold)),
            ColumnDivider(space: spaceVeryNear),
            CText(text: description, align: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
