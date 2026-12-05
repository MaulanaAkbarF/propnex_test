import 'package:flutter/material.dart';

import '../../../../core/constant_values/constant_int_and_double.dart';

class ColumnDivider extends StatelessWidget {
  final double? space;
  final double? spaceBetweenSeparator;
  final Color? color;
  final bool? showTopPadding;
  const ColumnDivider({super.key, this.space, this.spaceBetweenSeparator, this.color, this.showTopPadding});
  @override
  Widget build(BuildContext context) {
    if (color != null) {
      return Column(
      children: [
        if (showTopPadding == null || showTopPadding == true) SizedBox(width: double.infinity, height: spaceBetweenSeparator ?? spaceNear),
        Container(height: space ?? 1.5, color: color),
        SizedBox(width: double.infinity, height: spaceBetweenSeparator ?? spaceNear),
      ],
    );
    }
    return SizedBox(height: space ?? spaceNear);
  }
}

class RowDivider extends StatelessWidget {
  final double? space;
  final Color? color;
  const RowDivider({super.key, this.space, this.color});
  @override
  Widget build(BuildContext context) {
    if (color != null) return Container(width: space ?? 1.5, color: color);
    return SizedBox(width: space ?? spaceNear);
  }
}
