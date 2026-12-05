import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/functions/logger_func.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../custom_subwidget/on_validation_warning.dart';
import '../custom_text/custom_text.dart';

class RadioItem {
  final String text;
  final Widget? child;

  const RadioItem({
    required this.text,
    this.child,
  });
}

class CustomRadioButtonGroup extends StatefulWidget {
  final List<RadioItem> listRadioItem;
  final void Function(RadioItem) onSelected;
  final int? selectedIndex;
  final bool enabled;
  final bool? isRequired;
  final FormFieldValidator<int?>? validator;
  final Axis axis;
  final TextStyle? style;
  final bool reverse;

  const CustomRadioButtonGroup({
    super.key,
    required this.listRadioItem,
    required this.onSelected,
    this.selectedIndex,
    this.enabled = true,
    this.isRequired = true,
    this.validator,
    this.axis = Axis.horizontal,
    this.style,
    this.reverse = false,
  });

  @override
  CustomRadioButtonGroupState createState() => CustomRadioButtonGroupState();
}

class CustomRadioButtonGroupState extends State<CustomRadioButtonGroup> {
  final FocusNode _focusNode = FocusNode();
  late int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex ?? -1;
  }

  @override
  void didUpdateWidget(CustomRadioButtonGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      setState(() => _selectedIndex = widget.selectedIndex != -1 ? widget.selectedIndex : null);
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<int?>(
      initialValue: _selectedIndex,
      validator: widget.validator ?? ((widget.isRequired == false) ? null : (value) {
        if (value == null || value == -1) return context.tr('info_global.warning_validatorchooseoption');
        return null;
      }),
      builder: (FormFieldState<int?> formFieldState) {
        return AbsorbPointer(
          absorbing: !widget.enabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              widget.axis == Axis.vertical ? _buildVerticalLayout(formFieldState) : _buildHorizontalLayout(formFieldState),
              if (formFieldState.hasError)  OnValidationWarning(form: formFieldState, message: formFieldState.errorText ?? context.tr('info_global.warning_validatorchooseoption'),),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHorizontalLayout(FormFieldState<int?> formFieldState) => Column(children: _buildRows(formFieldState));

  Widget _buildVerticalLayout(FormFieldState<int?> formFieldState) {
    return Column(
      children: List.generate(widget.listRadioItem.length, (index) {
        final radioItem = widget.listRadioItem[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Focus(
              focusNode: _focusNode,
              canRequestFocus: true,
              skipTraversal: true,
              child: RadioListTile<int>(
                contentPadding: EdgeInsets.zero,
                activeColor: ThemeColors.primary(context),
                title: CText(
                  text: radioItem.text,
                  style: widget.style,
                ),
                value: index,
                // ignore: deprecated_member_use
                groupValue: _selectedIndex,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSquare * .75)),
                controlAffinity: widget.reverse ? ListTileControlAffinity.trailing : ListTileControlAffinity.leading,
                // ignore: deprecated_member_use
                onChanged: (value) {
                  if (widget.enabled) {
                    setState(() {
                      _selectedIndex = value;
                      formFieldState.didChange(value);
                      formFieldState.validate();
                    });
                    if (value != null) widget.onSelected(radioItem);
                    FocusScope.of(context).nextFocus();
                  } else {
                    clog('Radio Button Disable');
                  }
                },
              ),
            ),
            if (radioItem.child != null && _selectedIndex == index)
              Padding(
                padding: EdgeInsets.only(
                  left: widget.reverse ? 0 : 42.0,
                  right: widget.reverse ? 42.0 : 0,
                  bottom: 8.0,
                ),
                child: radioItem.child!,
              ),
          ],
        );
      }),
    );
  }

  List<Widget> _buildRows(FormFieldState<int?> formFieldState) {
    List<Widget> rows = [];
    for (int i = 0; i < widget.listRadioItem.length; i += 4) {
      rows.add(Row(children: _buildRadioButtons(i, min(i + 3, widget.listRadioItem.length), formFieldState)));
      if (i + 3 < widget.listRadioItem.length) {
        rows.add(Row(children: _buildRadioButtons(i + 3, min(i + 4, widget.listRadioItem.length), formFieldState)));
      }
    }
    return rows;
  }

  List<Widget> _buildRadioButtons(int start, int end, FormFieldState<int?> formFieldState) {
    return List.generate(end - start, (index) {
      final radioItem = widget.listRadioItem[start + index];
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Focus(
              focusNode: _focusNode,
              canRequestFocus: true,
              skipTraversal: true,
              child: RadioListTile<int>(
                contentPadding: EdgeInsets.zero,
                activeColor: ThemeColors.primary(context),
                title: CText(
                  text: radioItem.text,
                  style: widget.style,
                ),
                value: start + index,
                // ignore: deprecated_member_use
                groupValue: _selectedIndex,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSquare * .75)),
                controlAffinity: widget.reverse ? ListTileControlAffinity.trailing : ListTileControlAffinity.leading,
                // ignore: deprecated_member_use
                onChanged: (value) {
                  if (widget.enabled) {
                    setState(() {
                      _selectedIndex = value;
                      formFieldState.didChange(value);
                      formFieldState.validate();
                    });
                    if (value != null) widget.onSelected(radioItem);
                    FocusScope.of(context).nextFocus();
                  } else {
                    clog('Radio Button Disable');
                  }
                },
              ),
            ),
            if (radioItem.child != null && _selectedIndex == index)
              Padding(
                padding: EdgeInsets.only(
                  left: widget.reverse ? 0 : 42.0,
                  right: widget.reverse ? 42.0 : 0,
                  bottom: 8.0,
                ),
                child: radioItem.child!,
              ),
          ],
        ),
      );
    });
  }
}