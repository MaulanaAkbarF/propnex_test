import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../../../ui/_components/media/media_widgets.dart';
import '../../button/button_progress/animation_progress.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';

class CustomDialogTwoButton extends StatelessWidget {
  final String? lottiePath;
  final String? imagePathPNG;
  final IconData? iconData;
  final double? sizeContentImages;
  final Color? colorContentImages;
  final String header;
  final String description;
  final TextStyle? headerTextStyle;
  final TextStyle? descriptionTextStyle;
  final String? acceptedText;
  final String? loadingAcceptedText;
  final TextStyle? acceptedTextStyle;
  final Function() acceptedOnTap;
  final String? declinedText;
  final String? loadingDeclinedText;
  final TextStyle? declinedTextStyle;
  final Function()? declinedOnTap;

  const CustomDialogTwoButton({
    super.key,
    this.lottiePath,
    this.imagePathPNG,
    this.iconData,
    this.sizeContentImages,
    this.colorContentImages,
    required this.header,
    required this.description,
    this.headerTextStyle,
    this.descriptionTextStyle,
    this.acceptedText,
    this.loadingAcceptedText,
    this.acceptedTextStyle,
    required this.acceptedOnTap,
    this.declinedText,
    this.loadingDeclinedText,
    this.declinedTextStyle,
    this.declinedOnTap,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      surfaceTintColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      insetPadding: EdgeInsets.all(paddingPageMid),
      child: Align(
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            color: ThemeColors.greyLowContrast(context),
            borderRadius: BorderRadius.circular(radiusSquare),
            boxShadow: [
              BoxShadow(
                color: ThemeColors.grey(context).withValues(alpha: shadowOpacityHigh),
                spreadRadius: 1,
                blurRadius: shadowBlurMid,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(paddingFar),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  lottiePath != null ? LoadLottieAsset(path: lottiePath!, width: sizeContentImages, height: sizeContentImages)
                      : imagePathPNG != null ? loadImageAssetPNG(path: imagePathPNG!, width: sizeContentImages, height: sizeContentImages, color: colorContentImages)
                      : iconData != null ? Icon(iconData, size: sizeContentImages, color: colorContentImages) : SizedBox(),
                  CText(text: header, maxLines: 3, align: TextAlign.center, style: headerTextStyle ?? TextStyles.semiGiant(context).copyWith(color: ThemeColors.surface(context), fontWeight: FontWeight.bold)),
                  ColumnDivider(),
                  CText(text: description, align: TextAlign.center, style: descriptionTextStyle ?? TextStyles.semiLarge(context).copyWith(color: ThemeColors.surface(context))),
                  ColumnDivider(space: spaceFar),
                  AnimateProgressButton(
                    labelButton: acceptedText,
                    labelButtonStyle: acceptedTextStyle ?? TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                    labelProgress: loadingAcceptedText,
                    onTap: () async => acceptedOnTap(),
                  ),
                  ColumnDivider(),
                  AnimateProgressButton(
                    labelButton: declinedText ?? context.tr('button_global.close'),
                    labelButtonStyle: declinedTextStyle ?? TextStyles.medium(context).copyWith(color: Colors.black, fontWeight: FontWeight.bold),
                    labelProgress: loadingDeclinedText,
                    containerColor: Colors.transparent,
                    useShadow: false,
                    onTap: () async => declinedOnTap != null ? declinedOnTap!() : Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}