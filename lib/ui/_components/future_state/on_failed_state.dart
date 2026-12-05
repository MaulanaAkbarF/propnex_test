import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../button/button_progress/animation_progress.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';

/// Widget yang dipanggil ketika fungsi Future Builder atau State gagal memuat data atau terjadi suatu masalah
class OnFailedState extends StatelessWidget {
  const OnFailedState({
    super.key,
    this.response,
    this.description,
    this.buttonLabel,
    this.onTap,
  });

  final String? response;
  final String? description;
  final String? buttonLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CText(text: response ?? context.tr('card_failedstate.title'), align: TextAlign.center, style: TextStyles.semiLarge(context).copyWith(color: ThemeColors.red(context), fontWeight: FontWeight.bold)),
          if (description != null)...[
            ColumnDivider(space: 2),
            CText(text: description!, align: TextAlign.center, style: TextStyles.medium(context).copyWith(color: ThemeColors.grey(context))),
          ],
          if (onTap != null)...[
            ColumnDivider(space: paddingFar),
            AnimateProgressButton(
              labelButton: buttonLabel ?? context.tr('button_global.reload'),
              containerColor: ThemeColors.blueHighContrast(context),
              shadowColor: ThemeColors.surface(context),
              fitButton: true,
              width: getMediaQueryWidth(context) * .5,
              // containerRadius: radiusCircle,
              onTap: () => onTap!(),
            ),
          ]
        ],
      ),
    );
  }
}
