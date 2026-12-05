import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../../core/utilities/extensions/primitive_data/string_ext.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';

class SettingMenuDropdown extends StatefulWidget {
  final String? semantics;
  final String? labelButton;
  final String? labelDescription;
  final EdgeInsets? margin;
  final EdgeInsets? marginButtonLabel;
  final CrossAxisAlignment? crossAxisAlignment;
  final double? width;
  final double? height;
  final Color? containerColor;
  final Color? containerColorStart;
  final Color? containerColorEnd;
  final double? containerOpacity;
  final double? containerRadius;
  final Color? shadowColor;
  final Offset? shadowOffset;
  final double? shadowBlurRadius;
  final Color? borderColor;
  final double? borderOpacity;
  final double? borderRadius;
  final double? borderSize;
  final TextAlign? textAlign;
  final TextStyle? labelButtonStyle;
  final Widget? prefixIcon;
  final bool? fitButton;
  final bool? useSwitch;
  final bool? valueSwitch;
  final ValueChanged<bool?>? onChangedSwitch;
  final List<String> items;
  final String value;
  final ValueChanged<String?>? onChanged;
  final Function(PointerHoverEvent)? onHover;
  final Function(PointerExitEvent)? onExit;

  const SettingMenuDropdown({
    super.key,
    this.semantics,
    this.labelButton,
    this.labelDescription,
    this.margin,
    this.marginButtonLabel,
    this.crossAxisAlignment,
    this.width,
    this.height,
    this.containerColor,
    this.containerColorStart,
    this.containerColorEnd,
    this.containerOpacity,
    this.containerRadius,
    this.shadowColor,
    this.shadowOffset,
    this.shadowBlurRadius,
    this.borderColor,
    this.borderOpacity,
    this.borderRadius,
    this.borderSize,
    this.textAlign,
    this.labelButtonStyle,
    this.prefixIcon,
    this.fitButton,
    this.useSwitch,
    this.valueSwitch,
    this.onChangedSwitch,
    this.items = const [],
    this.value = '',
    this.onChanged,
    this.onHover,
    this.onExit
  });

  @override
  State<SettingMenuDropdown> createState() => _SettingMenuDropdownState();
}

class _SettingMenuDropdownState extends State<SettingMenuDropdown> {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semantics ?? widget.labelButton?.capitalizeFirstWord,
      child: MouseRegion(
        onHover: kIsWeb ? widget.onHover : null,
        onExit: kIsWeb ? widget.onExit : null,
        child: Container(
          margin: widget.margin,
          width: widget.fitButton != null && widget.fitButton! ? widget.width : null,
          height: widget.height ?? heightTall,
          constraints: const BoxConstraints(minHeight: 20),
          decoration: BoxDecoration(
            gradient: (widget.containerColorStart != null && widget.containerColorEnd != null)
                ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [widget.containerColorStart ?? Colors.transparent, widget.containerColorEnd ?? Colors.transparent]) : null,
            color: (widget.containerColorStart != null && widget.containerColorEnd != null) ? null
                : widget.containerColor != null ? widget.containerColor?.withValues(alpha: widget.containerOpacity
                ?? (widget.containerColor! == Colors.transparent ? 0.0 : 1.0)) : ThemeColors.surface(context),
            borderRadius: BorderRadius.circular(widget.containerRadius ?? radiusTriangle),
            border: Border.all(color: widget.borderColor?.withValues(alpha: widget.borderOpacity ?? 1.0) ?? Colors.transparent, width: widget.borderSize ?? 1),
            boxShadow: widget.shadowColor == null ? [] : [
              BoxShadow(
                color: widget.shadowColor!.withValues(alpha: .15),
                offset: widget.shadowOffset ?? const Offset(0, 1),
                blurRadius: widget.shadowBlurRadius ?? shadowBlurLow,
              ),
            ],
          ),
          child: Padding(
            padding: widget.marginButtonLabel != null ? widget.marginButtonLabel!
                : widget.useSwitch != null && widget.valueSwitch != null
                ? EdgeInsets.only(left: paddingMid, right: paddingNear * .5) : EdgeInsets.symmetric(horizontal: paddingMid),
            child: Row(
              children: [
                widget.prefixIcon ?? Container(),
                RowDivider(space: widget.prefixIcon != null ? spaceVeryNear : 0),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: widget.crossAxisAlignment ?? CrossAxisAlignment.start,
                    children: [
                      CText(text: widget.labelButton?.capitalizeFirstWord ?? context.tr('labels_global.setting_item'), align: widget.textAlign, maxLines: 1,
                        style: widget.labelButtonStyle ?? TextStyles.medium(context).copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (widget.labelDescription == null) ...[
                        const SizedBox()
                      ] else if (widget.labelDescription != null) ...[
                        CText(text: widget.labelDescription!, align: widget.textAlign, maxLines: 5, style: TextStyles.semiMedium(context)),
                      ]
                    ],
                  ),
                ),
                if (widget.useSwitch != null && widget.valueSwitch != null) Transform.scale(
                  scale: 0.7,
                  child: Switch(
                    trackColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) return ThemeColors.primary(context).withValues(alpha: .4);
                      return ThemeColors.primaryLowFillTransparent(context);
                    }),
                    thumbColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) return ThemeColors.primary(context);
                      return Colors.white;
                    }),
                    trackOutlineColor: WidgetStatePropertyAll(Colors.transparent),
                    padding: EdgeInsets.zero,
                    value: widget.valueSwitch!,
                    onChanged: widget.onChangedSwitch,
                  ),
                ),
                if (widget.useSwitch == null && widget.valueSwitch == null) DropdownButton<String>(
                  underline: const SizedBox(),
                  borderRadius: BorderRadius.circular(radiusSquare),
                  value: widget.value,
                  alignment: Alignment.centerRight,
                  onChanged: widget.onChanged,
                  items: widget.items.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: CText(text: value, style: TextStyles.semiMedium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context), fontWeight: FontWeight.w800)),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}