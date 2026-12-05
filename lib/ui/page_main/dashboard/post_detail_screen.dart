import 'package:boilerplate_2026/core/utilities/extensions/primitive_data/string_ext.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/models/post_model/post_data.dart';
import '../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../core/state_management/providers/post/post_provider.dart';
import '../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/functions/page_routes_func.dart';
import '../../../core/utilities/functions/system_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../_components/button/button_progress/animation_progress.dart';
import '../../_components/custom_scaffold/custom_appbar.dart';
import '../../_components/custom_scaffold/custom_scaffold.dart';
import '../../_components/custom_text/custom_text.dart';
import '../../_components/dialog/dialog_loading/custom_loading_dialog.dart';
import '../../_components/divider/custom_divider.dart';
import '../../_components/modal_bottom_sheet/regular_bottom_sheet.dart';
import 'post_form_screen.dart';

class PostDetailScreen extends StatefulWidget {
  final PostData post;

  const PostDetailScreen({super.key, required this.post});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  late PostData _post;

  @override
  void initState() {
    super.initState();
    _post = widget.post;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppearanceSettingProvider>(
      builder: (context, provider, child) {
        if (provider.isTabletMode.condition) {
          if (getMediaQueryWidth(context) > provider.tabletModePixel.value) return _setTabletLayout(context);
          if (getMediaQueryWidth(context) < provider.tabletModePixel.value) return _setPhoneLayout(context);
        }
        return _setPhoneLayout(context);
      },
    );
  }

  Widget _setPhoneLayout(BuildContext context) {
    return CustomScaffold(
      useSafeArea: true,
      useExtension: true,
      appBar: appBarWidget(context: context, title: context.tr('posts.detail_title'), showBackButton: true),
      body: _bodyWidget(context),
      bottomNavigation: _bottomNavigation(context),
    );
  }

  Widget _setTabletLayout(BuildContext context) {
    return CustomScaffold(
      useSafeArea: true,
      useExtension: true,
      appBar: appBarWidget(context: context, title: context.tr('posts.detail_title'), showBackButton: true),
      body: _bodyWidget(context),
      bottomNavigation: _bottomNavigation(context),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(vertical: paddingMid),
      children: [
        CText(
          text: context.tr('posts.posts_number', namedArgs: {'id': _post.id.toString()}),
          style: TextStyles.medium(context).copyWith(color: ThemeColors.primary(context), fontWeight: FontWeight.bold),
        ),
        ColumnDivider(space: spaceMid),
        CText(
          text: context.tr('posts.title_label'),
          style: TextStyles.medium(context).copyWith(color: ThemeColors.typography(context)),
        ),
        ColumnDivider(space: spaceVeryNear),
        CText(
          text: _post.title.capitalizeFirstWord,
          style: TextStyles.semiGiant(context).copyWith(fontWeight: FontWeight.bold),
        ),
        ColumnDivider(space: spaceMid),
        CText(
          text: context.tr('posts.body_label'),
          style: TextStyles.medium(context).copyWith(color: ThemeColors.secondary(context), fontWeight: FontWeight.w600),
        ),
        ColumnDivider(space: spaceVeryNear),
        CText(text: _post.body, align: TextAlign.start),
        ColumnDivider(),
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.copy_rounded, size: iconBtnMid),
              style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.infoLowFillTransparent(context))),
              onPressed: () => copyText(
                context,
                '${context.tr('posts.title_label')}: ${_post.title.capitalizeFirstWord}\n\n''${context.tr('posts.body_label')}:\n${_post.body.trim()}',
                response: context.tr('posts.copy_success'),
              )
            ),
            RowDivider(),
            IconButton(
              icon: Icon(Icons.share, size: iconBtnMid),
              style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.primaryLowFillTransparent(context))),
              onPressed: () => shareContent(
                context,
                '${_post.title.capitalizeFirstWord}\n\n${_post.body.trim()}',
                subject: _post.title.capitalizeFirstWord,
              )
            ),
          ],
        ),
      ],
    );
  }

  Widget _bottomNavigation(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        color: ThemeColors.onSurface(context),
        padding: EdgeInsets.all(paddingPageMid),
        child: Row(
          children: [
            Expanded(
              child: AnimateProgressButton(
                labelButton: context.tr('posts.edit_button'),
                onTap: () async {
                  final result = await startScreenSwipe<PostData>(context, PostFormScreen(post: _post));
                  if (result != null && mounted) setState(() => _post = result);
                },
              ),
            ),
            RowDivider(),
            Expanded(
              child: AnimateProgressButton(
                labelButton: context.tr('posts.delete_button'),
                labelButtonStyle: TextStyles.medium(context).copyWith(color: ThemeColors.danger(context), fontWeight: FontWeight.bold),
                containerColor: ThemeColors.dangerVeryLowContrast(context),
                useShadow: false,
                showLoading: false,
                showProcessing: false,
                onTap: () async => await _confirmDelete(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final result = await showRegularBottomSheet<bool?>(
      context: context,
      title: context.tr('posts.delete_title'),
      description: context.tr('posts.delete_description'),
      labelButton: context.tr('posts.cancel_button'),
      labelDeclineButton: context.tr('posts.delete_button'),
      axis: Axis.horizontal,
      swapButton: true,
      onTap: () async {
        Navigator.pop(context, false);
        return false;
      },
      onDeclineTap: () async {
        Navigator.pop(context, true);
        return true;
      },
    );
    if (result != true || !context.mounted) return;
    showCustomLoadingDialog(context);
    final deleted = await PostProvider.read(context)?.deletePost(context, _post.id) ?? false;
    hideCustomLoadingDialog(context);
    if (deleted && context.mounted) Navigator.pop(context);
  }
}
