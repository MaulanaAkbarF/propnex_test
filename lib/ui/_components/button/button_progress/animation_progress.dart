import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../../../../../core/constant_values/constant_asset.dart';
import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../../core/utilities/extensions/primitive_data/string_ext.dart';
import '../../../../../core/utilities/functions/convert_response_func.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../../../ui/_components/media/media_widgets.dart';
import '../../_other_custom_components/base_widget/advance_base_widget.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';

class AnimateProgressButton extends StatefulWidget {
  final Function onTap;
  final String? semantics;
  final String? labelButton;
  final String? subLabelButton;
  final String? labelProgress;
  final EdgeInsets? margin;
  final EdgeInsets? marginButtonLabel;
  final MainAxisAlignment? mainAxisAlignment;
  final double? width;
  final double? height;
  final Color? progressColor;
  final Color? containerColor;
  final Gradient? gradient;
  final double? containerOpacity;
  final double? containerRadius;
  final Color? shadowColor;
  final Offset? shadowOffset;
  final double? shadowBlurRadius;
  final Color? borderColor;
  final double? borderOpacity;
  final double? borderRadius;
  final double? borderSize;
  final double? xPosition;
  final double? yPosition;
  final TextAlign? textAlign;
  final TextStyle? labelButtonStyle;
  final TextStyle? subLabelButtonStyle;
  final Icon? icon;
  final String? iconBackImagePath;
  final double? iconHeight;
  final Widget? prefixImage;
  final Widget? suffixImage;
  final double? imageSpace;
  final bool? showProcessing;
  final bool? showLoading;
  final bool? fitButton;
  final bool? useArrow;
  final bool? useInkWell;
  final bool? useShadow;
  final bool? isExpandedText;
  final bool? enable;
  final bool? enableFirstCapitalize;
  final Color? arrowColor;
  final Color? splashColorInkWell;
  final Color? highlightColorInkWell;
  final Function(bool)? onHover;

  const AnimateProgressButton({
    super.key,
    required this.onTap,
    this.semantics,
    this.labelButton,
    this.subLabelButton,
    this.labelProgress,
    this.margin,
    this.marginButtonLabel,
    this.mainAxisAlignment,
    this.width,
    this.height,
    this.progressColor,
    this.containerColor,
    this.gradient,
    this.containerOpacity,
    this.containerRadius,
    this.shadowColor,
    this.shadowOffset,
    this.shadowBlurRadius,
    this.borderColor,
    this.borderOpacity,
    this.borderRadius,
    this.borderSize,
    this.xPosition,
    this.yPosition,
    this.textAlign,
    this.labelButtonStyle,
    this.subLabelButtonStyle,
    this.icon,
    this.iconBackImagePath,
    this.iconHeight,
    this.prefixImage,
    this.suffixImage,
    this.imageSpace,
    this.showProcessing = true,
    this.showLoading = true,
    this.fitButton,
    this.useArrow,
    this.useInkWell = true,
    this.useShadow = true,
    this.enable = true,
    this.isExpandedText = false,
    this.enableFirstCapitalize = true,
    this.arrowColor,
    this.splashColorInkWell,
    this.highlightColorInkWell,
    this.onHover
  });

  @override
  AnimateProgressButtonState createState() => AnimateProgressButtonState();
}

class AnimateProgressButtonState extends State<AnimateProgressButton> with SingleTickerProviderStateMixin {
  bool _loading = false;
  late AnimationController _controller;
  late CurvedAnimation _curvedAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _positionAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _curvedAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCirc);
    _opacityAnimation = Tween<double>(begin: 1, end: 0).animate(_curvedAnimation);
    _positionAnimation = Tween<Offset>(begin: Offset.zero, end: Offset(widget.xPosition ?? 0.0, widget.yPosition ?? -1.0)).animate(_curvedAnimation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semantics ?? widget.labelButton?.capitalizeFirstWord,
      child: Container(
        margin: widget.margin,
        width: widget.fitButton != null && widget.fitButton! ? widget.width : null,
        height: widget.height ?? (!_loading && widget.subLabelButton != null ? heightTall * 1.2 : heightTall),
        constraints: const BoxConstraints(minHeight: 20),
        decoration: BoxDecoration(
          gradient: widget.gradient,
          color: widget.containerColor != null ? widget.containerColor?.withValues(alpha: widget.containerOpacity
              ?? (widget.containerColor! == Colors.transparent ? 0.0 : (widget.enable != null) && widget.enable! ? 1.0: .3))
              : ThemeColors.primary(context).withValues(alpha: (widget.enable != null) && widget.enable! ? 1.0 : .3),
          borderRadius: BorderRadius.circular(widget.containerRadius ?? (widget.height != null ? funcResponseToDouble(widget.height) * .28 : radiusSquare * 1.1)),
          border: Border.all(color: widget.borderColor?.withValues(alpha: widget.borderOpacity ?? 1.0) ?? Colors.transparent, width: widget.borderSize ?? 1),
          boxShadow: (widget.enable != null) && !widget.enable! ? [] : widget.useShadow == false ? [] : widget.shadowColor == null ? [
            BoxShadow(
                color: ThemeColors.primary(context).withValues(alpha: .3),
                offset: const Offset(0, 7),
                blurRadius: shadowBlurHigh,
                spreadRadius: shadowSpreadLow * 0.5
            ),
          ] : [
            BoxShadow(
                color: widget.shadowColor!.withValues(alpha: .3),
                offset: widget.shadowOffset ?? const Offset(0, 7),
                blurRadius: widget.shadowBlurRadius ?? shadowBlurHigh,
                spreadRadius: 0
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.containerRadius ?? radiusSquare * 1.1),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onHover: kIsWeb ? widget.onHover : null,
              splashColor: widget.useInkWell != null && widget.useInkWell!
                  ? widget.splashColorInkWell != null ? widget.splashColorInkWell! : ThemeColors.surface(context).withValues(alpha: 0.2) : Colors.transparent,
              highlightColor: widget.useInkWell != null && widget.useInkWell!
                  ? widget.highlightColorInkWell != null ? widget.highlightColorInkWell! : ThemeColors.surface(context).withValues(alpha: 0.4) : Colors.transparent,
              onTap: () async {
                if ((widget.enable != null) && widget.enable! && !_loading) {
                  if (widget.showProcessing == null || widget.showProcessing!) setState(() => _loading = true);
                  await widget.onTap();
                  if (widget.showProcessing == null || widget.showProcessing!){
                    try {
                      if (mounted){
                        _controller.reverse();
                        if (mounted) _controller.forward();
                        await Future.delayed(const Duration(milliseconds: 300));
                        if (mounted) _controller.reverse();
                      }
                    } catch (e) {
                      // print('Terjadi masalah di animasi pada AnimateProgressButtonState: $e\n$s');
                    } finally {
                      if (mounted) setState(() => _loading = false);
                    }
                  }
                }
              },
              child: Padding(
                padding: widget.marginButtonLabel ?? EdgeInsets.symmetric(horizontal: paddingMid),
                child: Stack(
                  children: [
                    if (widget.showLoading == true && _loading) Align(
                      alignment: widget.useArrow != null && widget.useArrow! ? Alignment.centerLeft : Alignment.centerRight,
                      child: SizedBox(
                        width: widget.height != null ? widget.height! * 0.6 : heightTall,
                        height: widget.height != null ? widget.height! * 0.6 : heightTall,
                        child: Center(
                          child: LoadingAnimationWidget.discreteCircle(
                            color: widget.progressColor ?? ThemeColors.typographyVeryHighContrast(context),
                            size: widget.height != null ? widget.height! * 0.6 : heightTall * 0.5,
                            secondRingColor: ThemeColors.typographyLowContrast(context),
                            thirdRingColor: ThemeColors.typographyVeryLowContrast(context)
                          ),
                        ),
                      ),
                    ),
                    if (widget.useArrow != null && widget.useArrow!)
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (BuildContext context, Widget? child) {
                          return Opacity(
                            opacity: _opacityAnimation.value,
                            child: Transform.translate(
                              offset: _positionAnimation.value,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Align(
                                    alignment: widget.textAlign == TextAlign.start ? Alignment.centerLeft : Alignment.center,
                                    child: Row(
                                      mainAxisAlignment: widget.mainAxisAlignment != null ? widget.mainAxisAlignment! : widget.prefixImage != null || widget.icon != null ? MainAxisAlignment.start : MainAxisAlignment.center,
                                      children: [
                                        if (!_loading)...[
                                          widget.prefixImage != null
                                              ? SizedBox(
                                            width: widget.iconHeight ?? iconBtnMid,
                                            height: widget.iconHeight ?? iconBtnMid,
                                            child: widget.prefixImage,
                                          ) : widget.icon != null ? SizedBox(
                                            width: widget.iconHeight ?? iconBtnMid,
                                            height: widget.iconHeight ?? iconBtnMid,
                                            child: widget.icon,
                                          ) : SizedBox(),
                                          RowDivider(space: widget.prefixImage != null || widget.icon != null ? widget.imageSpace ?? spaceNear : 0),
                                        ],
                                        if (_loading && widget.prefixImage != null || _loading && widget.icon != null) RowDivider(space: widget.imageSpace ?? spaceFar * 0.9),
                                        if (!_loading && widget.subLabelButton != null)...[
                                          ConditionalExpanded(
                                            isExpanded: widget.isExpandedText ?? false,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                CMarqueeText(
                                                  text: _loading
                                                    ? widget.labelProgress != null && widget.labelProgress!.contains('_')
                                                    ? widget.labelProgress!
                                                    : widget.enableFirstCapitalize != null && widget.enableFirstCapitalize == false
                                                    ? widget.labelProgress ?? context.tr('button_global.proccessing')
                                                    : widget.labelProgress?.capitalizeFirstWord ?? context.tr('button_global.proccessing')
                                                    : widget.labelButton != null && widget.labelButton!.contains('_') ? widget.labelButton!
                                                    : widget.enableFirstCapitalize != null && widget.enableFirstCapitalize == false
                                                    ? widget.labelButton ?? context.tr('button_global.close')
                                                    : widget.labelButton?.capitalizeFirstWord ?? context.tr('button_global.close'),
                                                  align: widget.textAlign,
                                                  maxLines: 1,
                                                  style: widget.labelButtonStyle ?? TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                                                ),
                                                CMarqueeText(
                                                  text: widget.subLabelButton != null && widget.subLabelButton!.contains('_') ? widget.subLabelButton!
                                                    : widget.enableFirstCapitalize != null && widget.enableFirstCapitalize == false
                                                    ? widget.subLabelButton ?? context.tr('button_global.close')
                                                    : widget.subLabelButton?.capitalizeFirstWord ?? context.tr('button_global.close'),
                                                  align: widget.textAlign ?? TextAlign.center,
                                                  maxLines: 1,
                                                  style: widget.subLabelButtonStyle ?? TextStyles.semiMedium(context).copyWith(color: Colors.white),
                                                ),
                                              ],
                                            ),
                                          )
                                        ] else ...[
                                          ConditionalExpanded(
                                            isExpanded: widget.isExpandedText ?? false,
                                            child: Align(
                                              alignment: widget.textAlign == TextAlign.start ? Alignment.centerLeft : Alignment.center,
                                              child: CMarqueeText(
                                                text: _loading
                                                  ? widget.labelProgress != null && widget.labelProgress!.contains('_')
                                                  ? widget.labelProgress!
                                                  : widget.enableFirstCapitalize != null && widget.enableFirstCapitalize == false
                                                  ? widget.labelProgress ?? context.tr('button_global.proccessing')
                                                  : widget.labelProgress?.capitalizeFirstWord ?? context.tr('button_global.proccessing')
                                                  : widget.labelButton != null && widget.labelButton!.contains('_') ? widget.labelButton!
                                                  : widget.enableFirstCapitalize != null && widget.enableFirstCapitalize == false
                                                  ? widget.labelButton ?? context.tr('button_global.close')
                                                  : widget.labelButton?.capitalizeFirstWord ?? context.tr('button_global.close'),
                                                align: widget.textAlign,
                                                maxLines: 1,
                                                style: widget.labelButtonStyle ?? TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (_loading && widget.suffixImage != null || _loading && widget.icon != null) RowDivider(space: widget.imageSpace ?? spaceFar * 0.9),
                                        if (!_loading)...[
                                          widget.suffixImage != null
                                          ? SizedBox(
                                            width: widget.iconHeight ?? iconBtnMid,
                                            height: widget.iconHeight ?? iconBtnMid,
                                            child: widget.suffixImage,
                                          ) : widget.icon != null ? SizedBox(
                                            width: widget.iconHeight ?? iconBtnMid,
                                            height: widget.iconHeight ?? iconBtnMid,
                                            child: widget.icon,
                                          ) : SizedBox(),
                                          RowDivider(space: widget.suffixImage != null ? spaceNear : 0),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Align(alignment: Alignment.centerRight,
                                    child: Opacity(
                                      opacity: widget.enable != null && widget.enable! ? 1.0 : 0.3,
                                      child: RotatedBox(quarterTurns: 1, child: loadImageAssetSVG(path: widget.iconBackImagePath ?? iconArrowUp,
                                          colorFilter: widget.arrowColor != null
                                            ? ColorFilter.mode(widget.arrowColor!, BlendMode.srcIn)
                                            : widget.enable != null && widget.enable!
                                            ? ColorFilter.mode(Colors.white, BlendMode.srcIn) : null
                                        )
                                      ),
                                    )
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    else
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (BuildContext context, Widget? child) {
                          return Opacity(
                            opacity: _opacityAnimation.value,
                            child: Transform.translate(
                              offset: _positionAnimation.value,
                              child: Row(
                                mainAxisAlignment: widget.mainAxisAlignment ?? MainAxisAlignment.center,
                                children: [
                                  if (!_loading)...[
                                    widget.prefixImage != null
                                        ? SizedBox(
                                      width: widget.iconHeight ?? iconBtnMid,
                                      height: widget.iconHeight ?? iconBtnMid,
                                      child: widget.prefixImage,
                                    ) : widget.icon != null ? SizedBox(
                                      width: widget.iconHeight ?? iconBtnMid,
                                      height: widget.iconHeight ?? iconBtnMid,
                                      child: widget.icon,
                                    ) : SizedBox(),
                                    RowDivider(space: widget.prefixImage != null || widget.icon != null ? widget.imageSpace ?? spaceNear : 0),
                                  ],
                                  if (!_loading && widget.subLabelButton != null)...[
                                    ConditionalExpanded(
                                      isExpanded: widget.isExpandedText ?? false,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          CMarqueeText(
                                            text: _loading
                                                ? widget.labelProgress != null && widget.labelProgress!.contains('_')
                                                ? widget.labelProgress!
                                                : widget.enableFirstCapitalize != null && widget.enableFirstCapitalize == false
                                                ? widget.labelProgress ?? context.tr('button_global.proccessing')
                                                : widget.labelProgress?.capitalizeFirstWord ?? context.tr('button_global.proccessing')
                                                : widget.labelButton != null && widget.labelButton!.contains('_') ? widget.labelButton!
                                                : widget.enableFirstCapitalize != null && widget.enableFirstCapitalize == false
                                                ? widget.labelButton ?? context.tr('button_global.close')
                                                : widget.labelButton?.capitalizeFirstWord ?? context.tr('button_global.close'),
                                            align: widget.textAlign,
                                            maxLines: 1,
                                            style: widget.labelButtonStyle ?? TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                                          ),
                                          CMarqueeText(
                                            text: widget.subLabelButton != null && widget.subLabelButton!.contains('_') ? widget.subLabelButton!
                                                : widget.enableFirstCapitalize != null && widget.enableFirstCapitalize == false
                                                ? widget.subLabelButton ?? context.tr('button_global.close')
                                                : widget.subLabelButton?.capitalizeFirstWord ?? context.tr('button_global.close'),
                                            align: widget.textAlign ?? TextAlign.center,
                                            maxLines: 1,
                                            style: widget.subLabelButtonStyle ?? TextStyles.semiMedium(context).copyWith(color: Colors.white),
                                          ),
                                        ],
                                      ),
                                    )
                                  ] else ...[
                                    ConditionalExpanded(
                                      isExpanded: widget.isExpandedText ?? false,
                                      child: Align(
                                        alignment: widget.textAlign == TextAlign.start ? Alignment.centerLeft : Alignment.center,
                                        child: CMarqueeText(
                                          text:_loading
                                              ? widget.labelProgress != null && widget.labelProgress!.contains('_')
                                              ? widget.labelProgress!
                                              : widget.enableFirstCapitalize != null && widget.enableFirstCapitalize == false
                                              ? widget.labelProgress ?? context.tr('button_global.proccessing')
                                              : widget.labelProgress?.capitalizeFirstWord ?? context.tr('button_global.proccessing')
                                              : widget.labelButton != null && widget.labelButton!.contains('_') ? widget.labelButton!
                                              : widget.enableFirstCapitalize != null && widget.enableFirstCapitalize == false
                                              ? widget.labelButton ?? context.tr('button_global.close')
                                              : widget.labelButton?.capitalizeFirstWord ?? context.tr('button_global.close'),
                                          align: widget.textAlign,
                                          maxLines: 1,
                                          style: widget.labelButtonStyle ?? TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (!_loading)...[
                                    RowDivider(space: widget.suffixImage != null || widget.icon != null ? widget.imageSpace ?? spaceNear : 0),
                                    widget.suffixImage != null
                                        ? SizedBox(
                                      width: widget.iconHeight ?? iconBtnMid,
                                      height: widget.iconHeight ?? iconBtnMid,
                                      child: widget.suffixImage,
                                    ) : widget.icon != null ? SizedBox(
                                      width: widget.iconHeight ?? iconBtnMid,
                                      height: widget.iconHeight ?? iconBtnMid,
                                      child: widget.icon,
                                    ) : SizedBox(),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}