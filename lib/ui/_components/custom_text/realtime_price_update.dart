import 'package:flutter/material.dart';

import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/extensions/primitive_data/string_ext.dart';
import '../../../../core/utilities/functions/convert_response_func.dart';
import '../../../../core/utilities/functions/input_func.dart';
import '../../../../core/utilities/functions/logger_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../divider/custom_divider.dart';
import 'custom_text.dart';

class RealtimePriceUpdate extends StatefulWidget {
  final String initValue;
  final double? percent;
  final String? title;
  final String? suffix;
  const RealtimePriceUpdate({super.key, required this.initValue, this.percent, this.title, this.suffix});

  @override
  State<RealtimePriceUpdate> createState() => RealtimePriceUpdateState();
}

class RealtimePriceUpdateState extends State<RealtimePriceUpdate> {
  String value = '';

  @override
  void initState() {
    clog("RealtimePriceUpdate INIT VALUE: ${widget.initValue}");
    value = _calculatePrice(widget.initValue);
    super.initState();
  }

  @override
  void didUpdateWidget(covariant RealtimePriceUpdate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initValue != widget.initValue || oldWidget.percent != widget.percent) {
      setState(() => value = _calculatePrice(widget.initValue));
    }
  }

  void update(String newValue) => setState(() => value = _calculatePrice(newValue));

  String _calculatePrice(String rawValue) {
    double price = funcResponseToDouble(rawValue.removeDotsPrice);
    double percentage = widget.percent ?? 15;
    double finalPrice = price + (price * (percentage / 100));
    return finalPrice.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CText(text: widget.title ?? "Harga di pelanggan", style: TextStyles.semiMedium(context).copyWith(
          color: ThemeColors.timelineTextColor(context)
        )),
        RowDivider(space: spaceVeryNear),
        Flexible(
          child: CText(text: inputPriceWithFormat("Rp", value), maxLines: 1, style: TextStyles.semiMedium(context).copyWith(
            color: ThemeColors.primary(context),
            fontWeight: FontWeight.bold
          )),
        ),
        if (widget.suffix != null)...[
          CText(text: widget.suffix ?? '', style: TextStyles.semiMedium(context).copyWith(
            color: ThemeColors.primary(context),
            fontWeight: FontWeight.bold
          ))
        ],
      ],
    );
  }
}
