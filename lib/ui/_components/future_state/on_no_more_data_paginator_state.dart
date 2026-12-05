import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constant_values/constant_asset.dart';
import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../../ui/_components/media/media_widgets.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';

/// Widget yang dipanggil ketika Paginator sudah tidak ada data lagi
class OnNoMoreDataPaginatorState extends StatelessWidget {
  const OnNoMoreDataPaginatorState({
    super.key,
    this.response,
    this.description,
  });

  final String? response;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        loadImageAssetPNG(path: imgEmptyPhotoPlaceholderPNG, width: iconBtnVeryBig * 1.5, height: iconBtnVeryBig * 1.5),
        ColumnDivider(space: spaceVeryNear),
        CText(text: response ?? context.tr('card_emptystate.title'), maxLines: 1, style: TextStyles.semiLarge(context).copyWith(
          color: ThemeColors.primary(context),
          fontWeight: FontWeight.bold
        )),
        CText(text: description ?? context.tr('card_emptystate.description'), align: TextAlign.center, style: TextStyles.small(context).copyWith(
          color: ThemeColors.typographyVeryHighContrast(context)
        )),
      ],
    );
  }
}
