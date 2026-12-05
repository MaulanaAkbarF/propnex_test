import 'package:boilerplate_2026/core/constant_values/constant_asset.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../../ui/_components/media/media_widgets.dart';
import '../button/button_progress/animation_progress.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';

/// Widget yang dipanggil ketika fungsi Future Builder atau State menghasilkan data kosong/null
class OnEmptyState extends StatelessWidget {
  const OnEmptyState({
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
    return Container(
      padding: EdgeInsets.all(paddingFar),
      decoration: BoxDecoration(
        color: ThemeColors.primaryLowFillTransparent(context),
        borderRadius: BorderRadius.circular(radiusTriangle),
      ),
      child: Row(
        children: [
          loadImageAssetPNG(path: imgEmptyPhotoPlaceholderPNG, width: iconBtnBig, height: iconBtnBig),
          RowDivider(space: spaceMid),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CText(text: response ?? context.tr('card_emptystate.title'), maxLines: 1,
                  style: TextStyles.semiLarge(context).copyWith(fontWeight: FontWeight.bold)),
                CText(text: description ?? context.tr('card_emptystate.description')),
                if (onTap != null)...[
                  ColumnDivider(space: spaceVeryNear),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: AnimateProgressButton(
                          labelButton: buttonLabel ?? context.tr('button_global.reload'),
                          labelButtonStyle: TextStyles.semiMedium(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                          useShadow: false,
                          height: heightShort,
                          // containerRadius: radiusCircle,
                          onTap: () => onTap!(),
                        ),
                      ),
                      Expanded(flex: 2, child: SizedBox())
                    ],
                  )
                ]
              ],
            ),
          )
        ],
      ),
    );
  }
}
