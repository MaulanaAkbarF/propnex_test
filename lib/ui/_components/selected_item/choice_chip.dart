import 'package:flutter/material.dart';

import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';

class CustomFilterChipGroup extends StatefulWidget {
  final String title;
  final String? initialSelected;
  final String Function(String)? initialTextSelected;
  final List<String> options;
  final ValueChanged<String> onSelected;
  final Color? selectedColor;
  final bool? showCheckmark;

  const CustomFilterChipGroup({
    super.key,
    required this.title,
    this.initialSelected,
    this.initialTextSelected,
    required this.options,
    required this.onSelected,
    this.selectedColor,
    this.showCheckmark = true,
  });

  @override
  State<CustomFilterChipGroup> createState() => _CustomFilterChipGroupState();
}

class _CustomFilterChipGroupState extends State<CustomFilterChipGroup> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    if (widget.initialSelected != null && widget.options.contains(widget.initialSelected)) {
      _selected = widget.initialSelected;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CText(text: widget.title, maxLines: 1, style: TextStyles.semiLarge(context).copyWith(fontWeight: FontWeight.bold)),
        ColumnDivider(space: spaceVeryNear),
        Wrap(
          spacing: spaceVeryNear,
          runSpacing: 0,
          children: widget.options.map((option) {
            final bool isSelected = _selected == option;
            final String displayText = isSelected && widget.initialTextSelected != null ? widget.initialTextSelected!(option) : option;
            return ChoiceChip(
              label: Text(displayText),
              selected: isSelected,
              onSelected: (bool selected) {
                widget.onSelected(option);
                if (selected) {
                  setState(() => _selected = option);
                }
              },
              selectedColor: widget.selectedColor ?? ThemeColors.primary(context),
              backgroundColor: Colors.transparent,
              labelStyle: TextStyles.medium(context).copyWith(
                color: isSelected ? ThemeColors.onSurface(context) : ThemeColors.surface(context),
                fontWeight: FontWeight.w600
              ),
              shape: StadiumBorder(
                side: BorderSide(
                  color: widget.selectedColor ?? ThemeColors.primaryLowFillTransparent(context),
                  width: 1.5,
                ),
              ),
              showCheckmark: widget.showCheckmark,
              checkmarkColor: isSelected ? ThemeColors.onSurface(context) : ThemeColors.surface(context),
            );
          }).toList(),
        ),
      ],
    );
  }
}