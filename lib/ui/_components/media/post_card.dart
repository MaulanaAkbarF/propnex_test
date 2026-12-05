import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/models/post_model/post_data.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
  });

  final PostData post;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(paddingMid),
      decoration: BoxDecoration(
        color: ThemeColors.onSurface(context),
        borderRadius: BorderRadius.circular(radiusTriangle),
        boxShadow: [
          BoxShadow(
            color: ThemeColors.primaryLowFillTransparent(context),
            blurRadius: shadowBlurLow,
            spreadRadius: shadowSpreadLow,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CText(
            text: context.tr('dashboard_pages.posts_number', namedArgs: {'id': post.id.toString()}),
            style: TextStyles.small(context).copyWith(color: ThemeColors.primary(context), fontWeight: FontWeight.bold),
          ),
          ColumnDivider(space: spaceVeryNear),
          CText(
            text: post.title,
            maxLines: 2,
            style: TextStyles.semiMedium(context).copyWith(fontWeight: FontWeight.bold),
          ),
          ColumnDivider(space: spaceVeryNear),
          CText(
            text: post.body,
            maxLines: 3,
            style: TextStyles.small(context).copyWith(color: ThemeColors.secondary(context)),
          ),
        ],
      ),
    );
  }
}
