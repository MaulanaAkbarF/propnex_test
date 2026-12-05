import 'package:flutter/material.dart';

import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';

class DotsIndicator extends StatelessWidget {
  const DotsIndicator({
    super.key,
    required this.currentPage,
    required this.length,
    this.activeColor,
    this.inactiveColor,
    this.showCounter,
  });

  final int currentPage;
  final int length;
  final Color? activeColor;
  final Color? inactiveColor;
  final bool? showCounter;
  @override
  Widget build(BuildContext context) {
    if (length == 1) {
      return Container();
    }
    return Column(
      children: [
        if (showCounter == true)...[
          CText(text: "${currentPage + 1}/$length", style: TextStyles.semiMedium(context).copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
          ColumnDivider(space: spaceVeryNear)
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate((length), (index) {
            final isActive = index == currentPage;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 1.25),
              height: 5,
              width: isActive ? 21 : 5,
              decoration: BoxDecoration(
                color: isActive
                  ? activeColor ?? ThemeColors.primary(context)
                  : inactiveColor ?? ThemeColors.primaryLowFill(context),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}