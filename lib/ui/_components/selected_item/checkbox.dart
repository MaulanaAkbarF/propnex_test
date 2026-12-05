import 'dart:core';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/models/_utilities_models/model_text.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../custom_subwidget/on_validation_warning.dart';
import '../custom_text/custom_text.dart';

class CustomCheckbox extends StatefulWidget {
  final String value;
  final TextStyle? style;
  final ValueChanged<bool?> onChanged;
  final bool? initialValue;
  final bool? isRequired;
  final Color? onCheckedColor;
  final Color? backgroundColor;
  final ListTileTitleAlignment titleAlignment;
  final List<HighlightTextModel>? highlights;
  final FormFieldValidator<bool>? validator;

  const CustomCheckbox({
    super.key,
    this.style,
    required this.value,
    required this.onChanged,
    this.initialValue = false,
    this.isRequired = true,
    this.onCheckedColor,
    this.backgroundColor,
    this.titleAlignment = ListTileTitleAlignment.center,
    this.highlights,
    this.validator,
  });

  @override
  State<CustomCheckbox> createState() => _CustomCheckboxState();
}

class _CustomCheckboxState extends State<CustomCheckbox> {
  final GlobalKey<CustomCheckboxOnlyState> checkboxKey = GlobalKey<CustomCheckboxOnlyState>();
  late bool isSelected;

  @override
  void initState() {
    super.initState();
    isSelected = widget.initialValue!;
  }

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      initialValue: isSelected,
      /// Pakai widget Form dan deklarasikan global key-nya untuk mengaktifkan validator.
      /// Global key dideklarasikan masing-masing pada setiap form
      validator: widget.validator ?? ((widget.isRequired == false) ? null : (value){
        if (value == null || !value) return context.tr('info_global.warning_validatorcheckbox');
        return null;
      }),
      builder: (FormFieldState<bool> formFieldState) {
        return SizedBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.titleAlignment == ListTileTitleAlignment.center)...[
                CheckboxListTile(
                  value: isSelected,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  visualDensity: VisualDensity.compact,
                  side: BorderSide(width: 1.5, color: ThemeColors.primary(context).withValues(alpha: .6)),
                  checkColor: ThemeColors.primary(context),
                  onChanged: (newValue) {
                    setState(() {
                      isSelected = newValue ?? false;
                      widget.onChanged(newValue);
                      formFieldState.didChange(newValue);
                      formFieldState.validate();
                    });
                  },
                  title: CHighlightText(text: widget.value, highlights: widget.highlights,
                      style: widget.style ?? TextStyles.semiMedium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context)),
                      highlightStyle: widget.style ?? TextStyles.semiMedium(context).copyWith(color: ThemeColors.primary(context), fontWeight: FontWeight.bold)
                  ),
                  fillColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) return widget.onCheckedColor ?? ThemeColors.primary(context).withValues(alpha: .4);
                    return widget.backgroundColor ?? Colors.transparent;
                  }),
                  shape: ContinuousRectangleBorder(borderRadius: BorderRadiusGeometry.circular(radiusTriangle)),
                ),
                if (formFieldState.hasError) OnValidationWarning(form: formFieldState,
                    message: formFieldState.errorText ?? context.tr('info_global.warning_validatorcheckbox')),
              ] else ...[
                GestureDetector(
                  onTap: () => checkboxKey.currentState?.toggle(),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: CustomCheckboxOnly(
                          key: checkboxKey,
                          initialValue: false,
                          scale: .8,
                          onChanged: (newValue) {
                            setState(() {
                              isSelected = newValue ?? false;
                              widget.onChanged(newValue);
                              formFieldState.didChange(newValue);
                              formFieldState.validate();
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: spaceVeryNear),
                          child: CHighlightText(text: widget.value, highlights: widget.highlights,
                            style: widget.style ?? TextStyles.semiMedium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context)),
                            highlightStyle: widget.style ?? TextStyles.semiMedium(context).copyWith(color: ThemeColors.primary(context), fontWeight: FontWeight.bold)
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ]
            ],
          ),
        );
      },
    );
  }
}

class CustomCheckboxOnly extends StatefulWidget {
  final ValueChanged<bool?> onChanged;
  final bool? initialValue;
  final Color? onCheckedColor;
  final Color? backgroundColor;
  final double? scale;

  const CustomCheckboxOnly({
    super.key,
    required this.onChanged,
    this.initialValue = false,
    this.onCheckedColor,
    this.backgroundColor,
    this.scale = 1.2,
  });

  @override
  State<CustomCheckboxOnly> createState() => CustomCheckboxOnlyState();
}

class CustomCheckboxOnlyState extends State<CustomCheckboxOnly> {
  late bool isSelected;

  @override
  void initState() {
    super.initState();
    isSelected = widget.initialValue!;
  }

  bool toggle() {
    setChecked(!isSelected);
    return isSelected;
  }

  void setChecked(bool value) {
    if (isSelected != value) {
      setState(() => isSelected = value);
      widget.onChanged.call(value);
    }
  }

  void setCheckedSilent(bool value) {
    if (isSelected != value) {
      setState(() => isSelected = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: widget.scale,
      child: SizedBox(
        width: (widget.scale ?? 1.2) * 20,
        height: (widget.scale ?? 1.2) * 20,
        child: Checkbox(
          value: isSelected,
          visualDensity: VisualDensity.compact,
          side: BorderSide(width: 1.5, color: ThemeColors.primary(context).withValues(alpha: .6)),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          checkColor: ThemeColors.primary(context),
          onChanged: (newValue) {
            setState(() {
              isSelected = newValue ?? false;
              widget.onChanged(newValue);
            });
          },
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return widget.onCheckedColor ?? ThemeColors.primary(context).withValues(alpha: .4);
            return widget.backgroundColor ?? Colors.transparent;
          }),
          shape: ContinuousRectangleBorder(borderRadius: BorderRadiusGeometry.circular(radiusSquare)),
        ),
      ),
    );
  }
}