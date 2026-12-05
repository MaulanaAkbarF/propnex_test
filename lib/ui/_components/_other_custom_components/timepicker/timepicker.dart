import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../custom_text/custom_text.dart';

class CustomTimePicker extends StatefulWidget {
  final Function(DateTime) onChanged;
  final DateTime? initialDate;

  const CustomTimePicker({super.key, required this.onChanged, this.initialDate});

  @override
  State<CustomTimePicker> createState() => _CustomTimePickerState();
}

class _CustomTimePickerState extends State<CustomTimePicker> {
  late int _selectedHour = widget.initialDate?.hour ?? DateTime.now().hour;
  late int _selectedMinute = widget.initialDate?.minute ?? DateTime.now().minute;

  Widget _buildPickerItem(String text) {
    return Center(child: CText(text: text, maxLines: 1, style: TextStyles.large(context).copyWith(
      color: ThemeColors.typographyVeryHighContrast(context),
      fontWeight: FontWeight.bold
    )));
  }

  DateTime _buildDateTime() {
    final now = widget.initialDate ?? DateTime.now();
    return DateTime(now.year, now.month, now.day, _selectedHour, _selectedMinute);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 175,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 65,
                child: CupertinoPicker(
                  itemExtent: 40,
                  scrollController: FixedExtentScrollController(initialItem: _selectedHour),
                  onSelectedItemChanged: (int index) {
                    setState(() => _selectedHour = index);
                    widget.onChanged(_buildDateTime());
                  },
                  selectionOverlay: Container(color: Colors.transparent),
                  children: List<Widget>.generate(24, (int index) {
                    return _buildPickerItem(index.toString().padLeft(2, '0'));
                  }),
                ),
              ),
              CText(text: ":"),
              SizedBox(
                width: 65,
                child: CupertinoPicker(
                  itemExtent: 40,
                  scrollController: FixedExtentScrollController(initialItem: _selectedMinute),
                  onSelectedItemChanged: (int index) {
                    setState(() => _selectedMinute = index);
                    widget.onChanged(_buildDateTime());
                  },
                  selectionOverlay: Container(color: Colors.transparent),
                  children: List<Widget>.generate(60, (int index) {
                    return _buildPickerItem(index.toString().padLeft(2, '0'));
                  }),
                ),
              ),
            ],
          ),
          IgnorePointer(
            child: Center(
              child: Container(
                height: 40,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: ThemeColors.primary(context).withValues(alpha: .05),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}