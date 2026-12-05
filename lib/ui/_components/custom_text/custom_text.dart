import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';

import '../../../../core/models/_utilities_models/model_text.dart';
import '../../../../core/state_management/providers/_settings/preference_provider.dart';
import '../../../../core/utilities/functions/obfuscation_func/phone_number_obfuscation_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';

/// Widget custom text. [WAJIB] digunakan saat menambahkan elemen teks pada UI untuk menjaga konsistensi dan fleksibilitas
class CText extends StatelessWidget {
  final String text;
  final int? maxLines;
  final TextAlign? align;
  final TextStyle? style;
  final VoidCallback? onTap;

  const CText({
    super.key,
    required this.text,
    this.maxLines,
    this.align,
    this.style,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return onTap != null ? GestureDetector(
      onTap: () async => onTap!(),
      child: Container(
        color: Colors.transparent,
        child: Text(
          text,
          maxLines: maxLines ?? 10,
          textAlign: align ?? TextAlign.left,
          semanticsLabel: text,
          locale: Locale(PreferenceSettingProvider.read(context).language.countryId),
          style: style ?? TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context)),
        ),
      ),
    ) : Text(
      text,
      maxLines: maxLines ?? 10,
      textAlign: align ?? TextAlign.left,
      semanticsLabel: text,
      locale: Locale(PreferenceSettingProvider.read(context).language.countryId),
      style: style ?? TextStyles.medium(context).copyWith(),
    );
  }
}

/// Teks dengan fitur highlight. Digunakan saat perlu membuat teks dengan beberapa kata dicetak berbeda [highlight]
class CHighlightText extends StatelessWidget {
  final String text;
  final int? maxLines;
  final TextAlign? align;
  final TextStyle? style;
  final VoidCallback? onTap;
  final List<HighlightTextModel>? highlights;
  final TextStyle? highlightStyle;

  const CHighlightText({
    super.key,
    required this.text,
    this.maxLines,
    this.align,
    this.style,
    this.onTap,
    this.highlights,
    this.highlightStyle
  });

  @override
  Widget build(BuildContext context) {
    if (highlights == null || highlights!.isEmpty){
      return CText(text: text, maxLines: maxLines, align: align, style: style);
    } else {
      List<InlineSpan> spans = [];
      int currentIndex = 0;

      while (currentIndex < text.length) {
        HighlightTextModel? matchedHighlight;
        for (var highlight in highlights!) {
          int index = text.indexOf(highlight.text, currentIndex);
          if (index == currentIndex) {
            matchedHighlight = highlight;
            break;
          }
        }

        if (matchedHighlight != null) {
          final hStyle = highlightStyle ?? TextStyles.medium(context).copyWith(color: ThemeColors.primary(context), fontWeight: FontWeight.bold);
          if (matchedHighlight.text.contains('*')) {
            spans.addAll(phoneNumberMaskSpans(matchedHighlight.text, style: hStyle));
          } else {
            spans.add(
              TextSpan(
                text: matchedHighlight.text,
                style: hStyle,
                recognizer: TapGestureRecognizer()..onTap = matchedHighlight.onTap,
              ),
            );
          }
          currentIndex += matchedHighlight.text.length;
        } else {
          int nextHighlightIndex = text.length;
          for (var highlight in highlights!) {
            int index = text.indexOf(highlight.text, currentIndex);
            if (index != -1 && index < nextHighlightIndex) {
              nextHighlightIndex = index;
            }
          }

          String normalText = text.substring(currentIndex, nextHighlightIndex);
          if (normalText.isNotEmpty) {
            spans.add(TextSpan(text: normalText, style: style ?? TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context))));
          }
          currentIndex = nextHighlightIndex;
        }
      }
      return RichText(text: TextSpan(children: spans), textAlign: align ?? TextAlign.start);
    }
  }
}

/// Teks dengan fitur auto-scroll saat mencapai maxLines.
class CMarqueeText extends StatelessWidget {
  final String text;
  final int? maxLines;
  final TextAlign? align;
  final CrossAxisAlignment? crossAxisAlignment;
  final TextStyle? style;
  final VoidCallback? onTap;

  const CMarqueeText({
    super.key,
    required this.text,
    this.maxLines,
    this.align,
    this.crossAxisAlignment,
    this.style,
    this.onTap,
  });

  bool _isOverflowing(BuildContext context, TextStyle style, double maxWidth) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: maxLines ?? 1,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    return textPainter.didExceedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = style ?? TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context));

    Widget buildContent(double maxWidth) {
      final overflow = _isOverflowing(context, effectiveStyle, maxWidth);
      if (!overflow) return Text(text, style: effectiveStyle, maxLines: maxLines, textAlign: align);
      return Marquee(
        text: text,
        style: effectiveStyle,
        scrollAxis: Axis.horizontal,
        crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.center,
        blankSpace: 50.0,
        velocity: 50.0,
        pauseAfterRound: const Duration(seconds: 5),
        startPadding: 0.0,
        accelerationDuration: const Duration(milliseconds: 2500),
        accelerationCurve: Curves.linear,
        decelerationDuration: const Duration(milliseconds: 1000),
        decelerationCurve: Curves.easeOut,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final content = buildContent(constraints.maxWidth);
        if (onTap != null) {
          return GestureDetector(
            onTap: onTap,
            child: Container(
              color: Colors.transparent,
              child: content,
            ),
          );
        }
        return content;
      },
    );
  }
}

