import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/functions/webview_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';

/// Widget untuk menampilkan desain markdown dari teks markdown
class RegularMarkdown extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final WrapAlignment? alignment;
  const RegularMarkdown({super.key, required this.text, this.style, this.alignment});

  @override
  Widget build(BuildContext context) {
    return MarkdownBody(
      data: text,
      softLineBreak: true,
      onTapLink: (text, href, title) async {
        if (href != null) {
          launchURL(href);
          // await startScreenSwipe(context,  WebViewScreen(
          //   initialUrl: href,
          //   enableCapitalize: false,
          // ));
        }
      },
      styleSheet: MarkdownStyleSheet(
        h1: TextStyles.semiGiant(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.typographyVeryHighContrast(context)),
        h2: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.typographyVeryHighContrast(context)),
        h3: TextStyles.semiLarge(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.typographyVeryHighContrast(context)),
        h4: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.typographyVeryHighContrast(context)),
        h5: TextStyles.semiMedium(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.typographyVeryHighContrast(context)),
        h6: TextStyles.small(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.typographyVeryHighContrast(context)),
        h1Align: alignment ?? WrapAlignment.start,
        h2Align: alignment ?? WrapAlignment.start,
        h3Align: alignment ?? WrapAlignment.start,
        h4Align: alignment ?? WrapAlignment.start,
        h5Align: alignment ?? WrapAlignment.start,
        h6Align: alignment ?? WrapAlignment.start,
        textAlign: alignment ?? WrapAlignment.start,
        a: TextStyle(
          color: ThemeColors.primary(context),
          fontWeight: FontWeight.bold,
          decoration: TextDecoration.underline,
          decorationColor: ThemeColors.primary(context)
        ),
        p: style ?? TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context)),
        strong: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.typographyVeryHighContrast(context)),
        em: TextStyles.medium(context).copyWith(fontStyle: FontStyle.italic, color: ThemeColors.typographyVeryHighContrast(context)),
        listBullet: TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context)),
        listIndent: 12.0,
        blockSpacing: 1.0,
        code: TextStyles.verySmall(context).copyWith(fontFamily: "monospace", color: ThemeColors.typographyVeryHighContrast(context)),
        codeblockDecoration: BoxDecoration(
          color: ThemeColors.onSurface(context),
          borderRadius: BorderRadius.circular(radiusSharp),
        ),
        codeblockPadding: EdgeInsets.all(3),
        unorderedListAlign: WrapAlignment.start,
      ),
    );
  }
}
