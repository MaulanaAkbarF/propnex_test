import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../button/button_progress/animation_progress.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';

class CustomDialogAction extends StatelessWidget {
  final String? header;
  final String? description;
  final TextStyle? headerTextStyle;
  final TextStyle? descriptionTextStyle;
  final Widget child;
  final String? acceptedText;
  final String? loadingAcceptedText;
  final TextStyle? acceptedTextStyle;
  final Function() acceptedOnTap;
  final String? declinedText;
  final String? loadingDeclinedText;
  final TextStyle? declinedTextStyle;
  final Function()? declinedOnTap;

  const CustomDialogAction({
    super.key,
    this.header,
    this.description,
    this.headerTextStyle,
    this.descriptionTextStyle,
    required this.child,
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
                color: ThemeColors.grey(context).withValues(alpha: shadowOpacityMid),
                spreadRadius: shadowSpreadLow,
                blurRadius: shadowBlurHigh,
                offset: const Offset(0, shadowOffsetMid),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(paddingFar),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (header != null)...[
                    CText(text: header!, maxLines: 3, align: TextAlign.center, style: headerTextStyle ?? TextStyles.large(context).copyWith(color: ThemeColors.surface(context), fontWeight: FontWeight.bold)),
                    ColumnDivider(),
                  ],
                  if (description != null)...[
                    CText(text: description!, align: TextAlign.center, style: descriptionTextStyle ?? TextStyles.medium(context).copyWith(color: ThemeColors.surface(context))),
                    ColumnDivider(),
                  ],
                  child,
                  ColumnDivider(),
                  if (declinedOnTap != null)...[
                    Row(
                      children: [
                        Expanded(
                          child: AnimateProgressButton(
                            labelButton: declinedText ?? context.tr('button_global.back'),
                            labelButtonStyle: declinedTextStyle ?? TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                            labelProgress: loadingDeclinedText,
                            height: heightMid,
                            containerColor: ThemeColors.redHighContrast(context),
                            containerRadius: radiusSquare,
                            onTap: () async => declinedOnTap != null ? declinedOnTap!() : Navigator.pop(context),
                          ),
                        ),
                        RowDivider(),
                        Expanded(
                          child: AnimateProgressButton(
                            labelButton: acceptedText,
                            labelButtonStyle: acceptedTextStyle ?? TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                            labelProgress: loadingAcceptedText,
                            height: heightMid,
                            containerColor: ThemeColors.blueHighContrast(context),
                            containerRadius: radiusSquare,
                            onTap: () async => acceptedOnTap(),
                          ),
                        ),
                      ],
                    )
                  ],
                  if (declinedOnTap == null)...[
                    AnimateProgressButton(
                      labelButton: acceptedText,
                      labelButtonStyle: acceptedTextStyle ?? TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                      labelProgress: loadingAcceptedText,
                      height: heightMid,
                      containerColor: ThemeColors.blueHighContrast(context),
                      containerRadius: radiusSquare,
                      onTap: () async => acceptedOnTap(),
                    )
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}