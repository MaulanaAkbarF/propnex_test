import 'package:flutter/material.dart';

import '../../../../../core/constant_values/constant_asset.dart';
import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../../core/state_management/providers/_settings/preference_provider.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../../../ui/_components/media/media_widgets.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';

class LanguageLoginButton extends StatelessWidget {
  final VoidCallback onTap;

  const LanguageLoginButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 120,
          height: heightShort * 1.2,
          decoration: BoxDecoration(
            color: ThemeColors.primaryLowFillTransparent(context),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(radiusTriangle),
              topRight: Radius.circular(radiusSharp),
              bottomLeft: Radius.circular(radiusTriangle),
              bottomRight: Radius.circular(radiusSharp),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              loadImageAssetSVG(path: iconLogoSVG, colorFilter: ColorFilter.mode(Colors.grey.shade300, BlendMode.srcIn)),
              RowDivider(space: spaceVeryNear),
              CText(text: PreferenceSettingProvider.read(context).language.text(context), maxLines: 1,
                style: TextStyles.semiMedium(context).copyWith(color: Colors.white))
            ],
          ),
        ),
        RowDivider(space: spaceVeryNear),
        GestureDetector(
          onTap: () => onTap(),
          child: Container(
            width: 40,
            height: heightShort * 1.2,
            decoration: BoxDecoration(
              color: ThemeColors.primaryLowFillTransparent(context),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(radiusSharp),
                topRight: Radius.circular(radiusTriangle),
                bottomLeft: Radius.circular(radiusSharp),
                bottomRight: Radius.circular(radiusTriangle),
              ),
            ),
            child: Icon(Icons.keyboard_arrow_down_rounded, size: iconBtnMid, color: Colors.white),
          ),
        ),
      ],
    );
  }
}