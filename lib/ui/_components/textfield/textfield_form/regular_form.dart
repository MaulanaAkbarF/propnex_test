import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../../core/utilities/extensions/primitive_data/string_ext.dart';
import '../../../../../core/utilities/functions/convert_response_func.dart';
import '../../../../../core/utilities/functions/input_func.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';

class RegularTextField extends StatefulWidget {
  final TextEditingController controller;
  final double? height;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final EdgeInsets? margin;
  final EdgeInsets? marginTextField;
  final BorderRadius? borderRadius;
  final double? borderSize;
  final TextAlign? textAlign;
  final Widget? labelWidget;
  final String? labelText;
  final String? labelTextField;
  final TextStyle? labelStyle;
  final TextStyle? inputStyle;
  final int? maxLinesLabel;
  final String? hintText;
  final TextStyle? hintStyle;
  final Widget? prefixIcon;
  final Function()? prefixOnTap;
  final Widget? suffixIcon;
  final Function()? suffixOnTap;
  final Color? containerColor;
  final Color? borderColor;
  final Color? shadowColor;
  final Offset? shadowOffset;
  final double? shadowBlurRadius;
  final double? containerOpacity;
  final double? containerRadius;
  final double? borderOpacity;
  final double? borderFocusOpacity;
  final bool? isOnlyBottomBorder;
  final bool? autocorrect;
  final bool? enableSuggestions;
  final bool? enabled;
  final bool? readOnly;
  final bool? isRequired;
  final bool? useThousandSeparator;
  final bool? enableFirstCapitalize;
  final bool? showErrorText;
  final int? errorMaxLines;
  final int? minInput;
  final int? maxInput;
  final int? minInputAmount;
  final int? maxInputAmount;
  final int? minLines;
  final int? maxLines;
  final bool? enableAutovalidateMode;
  final Function(String)? onChanged;
  final Function(String)? onFieldSubmitted;
  final List<String>? autoFillHint;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction?  textInputAction;

  const RegularTextField({
    super.key,
    required this.controller,
    this.height,
    this.focusNode,
    this.keyboardType,
    this.labelWidget,
    this.labelText,
    this.labelTextField,
    this.labelStyle,
    this.inputStyle,
    this.maxLinesLabel,
    this.hintText,
    this.hintStyle,
    this.prefixIcon,
    this.prefixOnTap,
    this.suffixIcon,
    this.suffixOnTap,
    this.margin,
    this.marginTextField,
    this.borderRadius,
    this.borderSize,
    this.textAlign,
    this.containerColor,
    this.borderColor,
    this.shadowColor,
    this.shadowOffset,
    this.shadowBlurRadius,
    this.containerOpacity,
    this.containerRadius,
    this.borderOpacity,
    this.borderFocusOpacity,
    this.isOnlyBottomBorder,
    this.autocorrect,
    this.enableSuggestions,
    this.enabled,
    this.readOnly,
    this.isRequired = true,
    this.useThousandSeparator = false,
    this.enableFirstCapitalize = true,
    this.showErrorText = true,
    this.errorMaxLines,
    this.minInput,
    this.maxInput,
    this.minInputAmount,
    this.maxInputAmount,
    this.minLines,
    this.maxLines,
    this.enableAutovalidateMode = false,
    this.onChanged,
    this.onFieldSubmitted,
    this.autoFillHint,
    this.inputFormatters,
    this.textInputAction
  });

  @override
  State<RegularTextField> createState() => _RegularTextFieldState();
}

class _RegularTextFieldState extends State<RegularTextField> {
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    if (widget.enableAutovalidateMode == true) widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(RegularTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller && widget.enableAutovalidateMode == true) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (widget.enableAutovalidateMode != true) return;

    if (widget.maxInput != null && widget.controller.text.length >= widget.maxInput!) {
      if (_autovalidateMode != AutovalidateMode.always) {
        setState(() => _autovalidateMode = AutovalidateMode.always);
      }
    } else {
      if (_autovalidateMode != AutovalidateMode.onUserInteraction) {
        setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> widgets = [];
    if (widget.labelText != null && widget.labelText!.isNotEmpty) {
      if (widget.isRequired == null || widget.isRequired == false) widgets.add(CText(text: widget.enableFirstCapitalize == false ? widget.labelText! : widget.labelText!.capitalizeFirstWord, maxLines: widget.maxLinesLabel ?? 2, style: widget.labelStyle));
      if (widget.isRequired != null && widget.isRequired == true) {
        widgets.add(RichText(
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
          textAlign: TextAlign.start,
          text: TextSpan(
            children: <InlineSpan>[
              TextSpan(text: widget.enableFirstCapitalize == false ? widget.labelText : widget.labelText?.capitalizeFirstWord, style: widget.labelStyle ?? TextStyles.medium(context).copyWith(color: ThemeColors.surface(context))),
              const WidgetSpan(child: RowDivider(space: 2)),
              TextSpan(text: '*', style: TextStyles.medium(context).copyWith(color: ThemeColors.red(context))),
            ],
          ),
        ));
      }
      widgets.add(ColumnDivider(space: spaceNear));
    } else if (widget.labelWidget != null) {
      widgets.add(widget.labelWidget!);
    }

    List<TextInputFormatter> addInputFormatted = [];
    if (widget.inputFormatters == null && widget.maxInput != null) addInputFormatted.add(LengthLimitingTextInputFormatter(widget.maxInput));
    if (widget.inputFormatters == null && widget.keyboardType == TextInputType.number) {
      addInputFormatted.add(FilteringTextInputFormatter.digitsOnly);
    } else {
      if (widget.inputFormatters == null) addInputFormatted.add(FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9.,-_\s]')));
    }
    if (widget.useThousandSeparator == true) addInputFormatted.add(ThousandsSeparatorInputFormatter());

    widgets.add(
      Container(
        margin: widget.margin,
        height: widget.height,
        decoration: BoxDecoration(
          color: (widget.enabled != null) && !widget.enabled! ? ThemeColors.grey(context).withValues(alpha: .1) : widget.containerColor?.withValues(alpha: widget.containerOpacity ?? 1.0) ?? ThemeColors.primaryLowFillTransparent(context, opacity: .05),
          borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.containerRadius ?? radiusTriangle),
          // border: Border.all(
          //   color: borderColor?.withValues(alpha: borderOpacity ?? 1.0) ?? ThemeColors.primary(context),
          //   width: borderSize ?? 2,
          // ),
          boxShadow: widget.shadowColor == null ? [] : [
            BoxShadow(
              color: widget.shadowColor!.withValues(alpha: .1),
              offset: widget.shadowOffset ?? const Offset(0, 1.5),
              blurRadius: widget.shadowBlurRadius ?? shadowBlurLow,
            ),
          ],
        ),
        child: Theme(
          data: ThemeData(
            colorScheme: Theme.of(context).colorScheme,
          ),
          child: Padding(
            padding: widget.marginTextField ?? EdgeInsets.zero,
            child: TextFormField(
              autovalidateMode: _autovalidateMode,
              controller: widget.controller,
              keyboardType: widget.keyboardType,
              cursorColor: ThemeColors.typographyVeryHighContrast(context),
              cursorOpacityAnimates: true,
              cursorRadius: Radius.circular(radiusCircle),
              style: widget.inputStyle ?? TextStyles.medium(context).copyWith(color: ThemeColors.surface(context)),
              autocorrect: widget.autocorrect ?? (widget.keyboardType == TextInputType.emailAddress ? true : false),
              enableSuggestions: widget.enableSuggestions ?? (widget.keyboardType == TextInputType.emailAddress ? true : false),
              onChanged: widget.onChanged,
              autofillHints: widget.autoFillHint,
              inputFormatters: widget.inputFormatters ?? addInputFormatted,
              textAlign: widget.textAlign ?? TextAlign.left,
              focusNode: widget.focusNode ?? (widget.enabled == false ? FocusNode(skipTraversal: true) : null),
              enabled: widget.enabled,
              readOnly: widget.readOnly ?? false,
              minLines: widget.minLines ?? 1,
              maxLines: widget.maxLines ?? 1,
              textInputAction: widget.textInputAction ?? (widget.onFieldSubmitted != null ? TextInputAction.done : null),
              onFieldSubmitted: widget.onFieldSubmitted,
              /// Pakai widget Form dan deklarasikan global key-nya untuk mengaktifkan validator.
              /// Global key dideklarasikan masing-masing pada setiap form
              validator: widget.isRequired == false ? null : (value){
                if (value == null || value.trim().isEmpty && widget.minInput == null) return context.tr('info_global.warning_validatorfilldata');
                if (widget.maxInput != null && value.trim().length > widget.maxInput!) {
                  return context.tr('info_global.warning_validationinputmaxcharacter',
                      namedArgs: {'inputLength': widget.maxInput.toString()});
                }
                if (widget.minInput != null && value.trim().length < widget.minInput!){
                  if (widget.keyboardType == TextInputType.number) {
                    return context.tr('info_global.warning_validationinputnumber',
                        namedArgs: {'inputLength': widget.minInput.toString()});
                  } else {
                    return context.tr('info_global.warning_validationinputcharacter',
                        namedArgs: {'inputLength': widget.minInput.toString()});
                  }
                }
                if (widget.keyboardType == TextInputType.number){
                  if ((widget.minInputAmount != null) && funcResponseToInt(value.replaceAll(".", "")) < widget.minInputAmount!){
                    return context.tr('info_global.warning_validationinputamount_min', namedArgs: {'amount': formattedCurrency(funcResponseToDouble(widget.minInputAmount))});
                  } else if ((widget.maxInputAmount != null) && funcResponseToInt(value.replaceAll(".", "")) > widget.maxInputAmount!){
                    return context.tr('info_global.warning_validationinputamount_max', namedArgs: {'amount': formattedCurrency(funcResponseToDouble(widget.maxInputAmount))});
                  }
                }
                if (widget.keyboardType == TextInputType.emailAddress && !value.contains('@')){
                  return context.tr('info_global.warning_validatoremail');
                }
                return null;
              },
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(
                    top: widget.minLines != null || widget.maxLines != null ? paddingNear : 0,
                    bottom: widget.minLines != null || widget.maxLines != null ? paddingNear : 0,
                    right: spaceNear
                ),
                enabled: widget.enabled ?? true,
                hintText: widget.labelTextField == null ? widget.enableFirstCapitalize == false ? widget.hintText : widget.hintText?.capitalizeFirstWord : null,
                hintStyle: widget.hintStyle ?? TextStyles.medium(context).copyWith(color: ThemeColors.secondary(context).withValues(alpha: .5)),
                label: widget.labelTextField != null ? Text(widget.labelTextField?.capitalizeFirstWord ?? "", style: widget.labelStyle ??
                    TextStyles.medium(context).copyWith(color: ThemeColors.surface(context))) : null,
                errorStyle: (widget.showErrorText == false)
                    ? TextStyles.small(context).copyWith(color: Colors.transparent, fontSize: 0)
                    : TextStyles.small(context).copyWith(color: ThemeColors.danger(context)),
                errorMaxLines: widget.errorMaxLines ?? 10,
                errorBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: ThemeColors.danger(context), width: widget.borderSize ?? 2),
                    borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.containerRadius ?? radiusTriangle)
                ),
                prefixIcon: widget.prefixIcon != null ? GestureDetector(onTap: widget.prefixOnTap, child: widget.prefixIcon,) : SizedBox(width: spaceNear),
                prefixIconConstraints: BoxConstraints(minWidth: 1),
                suffixIcon: widget.suffixIcon != null ? GestureDetector(onTap: widget.suffixOnTap, child: widget.suffixIcon,) : null,
                border: widget.isOnlyBottomBorder != null && widget.isOnlyBottomBorder! ? UnderlineInputBorder(
                  borderSide: BorderSide(color: widget.borderColor?.withValues(alpha: widget.borderOpacity ?? 1.0) ?? ThemeColors.primary(context), width: widget.borderSize ?? 1),
                ) : OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.transparent, width: 0),
                    borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.containerRadius ?? radiusTriangle)
                ),
                enabledBorder: widget.isOnlyBottomBorder != null && widget.isOnlyBottomBorder! ? UnderlineInputBorder(
                  borderSide: BorderSide(color: widget.borderColor?.withValues(alpha: widget.borderOpacity ?? 1.0) ?? ThemeColors.primary(context), width: widget.borderSize ?? 1),
                ) : OutlineInputBorder(
                    borderSide: BorderSide(color: ThemeColors.secondaryRevert(context).withValues(alpha: widget.borderOpacity ?? 1.0), width: widget.borderSize ?? 2),
                    borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.containerRadius ?? radiusTriangle)
                ),
                focusedBorder: widget.isOnlyBottomBorder != null && widget.isOnlyBottomBorder! ? UnderlineInputBorder(
                  borderSide: BorderSide(color: widget.borderColor?.withValues(alpha: widget.borderOpacity ?? 1.0) ?? ThemeColors.primary(context).withValues(alpha: widget.borderFocusOpacity ?? 1.0), width: widget.borderSize ?? 1),
                ) : OutlineInputBorder(
                    borderSide: BorderSide(color: widget.borderColor?.withValues(alpha: widget.borderOpacity ?? 1.0) ?? ThemeColors.primary(context).withValues(alpha: widget.borderFocusOpacity ?? 1.0), width: widget.borderSize ?? 2),
                    borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.containerRadius ?? radiusTriangle)
                ),
                disabledBorder: widget.isOnlyBottomBorder != null && widget.isOnlyBottomBorder! ? UnderlineInputBorder(
                  borderSide: BorderSide(color: widget.borderColor?.withValues(alpha: widget.borderOpacity ?? 1.0) ?? ThemeColors.primary(context), width: widget.borderSize ?? 1),
                ) : OutlineInputBorder(
                    borderSide: BorderSide(color: ThemeColors.greyLowContrast(context).withValues(alpha: widget.borderOpacity ?? 1.0), width: widget.borderSize ?? 2),
                    borderRadius: widget.borderRadius ?? BorderRadius.circular(widget.containerRadius ?? radiusTriangle)
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: widgets);
  }
}