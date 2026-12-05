import 'package:boilerplate_2026/ui/_components/custom_text/custom_text.dart';
import 'package:boilerplate_2026/ui/page_main/dashboard/post_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constant_values/constant_enum.dart';
import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../core/state_management/providers/auth/user_provider.dart';
import '../../../core/state_management/providers/post/post_provider.dart';
import '../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/functions/page_routes_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../_components/custom_scaffold/custom_scaffold.dart';
import '../../_components/divider/custom_divider.dart';
import '../../_components/future_state/on_empty_state.dart';
import '../../_components/future_state/on_failed_state.dart';
import '../../_components/future_state/on_loading_widget.dart';
import '../../_components/media/post_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => PostProvider.read(context)?.loadPosts(context));

    return Consumer<AppearanceSettingProvider>(
      builder: (context, provider, child) {
        if (provider.isTabletMode.condition){
          if (getMediaQueryWidth(context) > provider.tabletModePixel.value) return _setTabletLayout(context);
          if (getMediaQueryWidth(context) < provider.tabletModePixel.value) return _setPhoneLayout(context);
        }
        return _setPhoneLayout(context);
      }
    );
  }

  Widget _setPhoneLayout(BuildContext context){
    return CustomScaffold(
      canPop: false,
      useSafeArea: true,
      avoidBottomInset: false,
      padding: EdgeInsets.zero,
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      canPop: false,
      useSafeArea: true,
      avoidBottomInset: false,
      padding: EdgeInsets.zero,
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    final userName = UserProvider.watch(context)?.user?.name?.trim();
    final displayName = userName != null && userName.isNotEmpty ? userName : context.tr('page_dashboard.header_user');

    return Consumer<PostProvider>(
      builder: (context, provider, child) {
        final postCount = provider.posts.length.toString();
        final postDescription = provider.state == ProviderState.SUCCESS || provider.state == ProviderState.EMPTY
          ? context.tr('dashboard_pages.posts_info_description', namedArgs: {'count': postCount})
          : provider.state == ProviderState.FAILED
            ? context.tr('dashboard_pages.posts_info_unavailable')
            : context.tr('dashboard_pages.posts_info_loading');
        return ListView(
          padding: EdgeInsets.all(paddingPageMid),
          shrinkWrap: true,
          children: [
            CText(
              text: context.tr('dashboard_pages.posts_welcome', namedArgs: {'name': displayName}),
              style: TextStyles.semiGiant(context).copyWith(fontWeight: FontWeight.bold),
            ),
            ColumnDivider(),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(paddingMid),
              decoration: BoxDecoration(color: ThemeColors.primaryLowFillTransparent(context), borderRadius: BorderRadius.circular(radiusTriangle)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CText(text: context.tr('dashboard_pages.posts_info_title'), style: TextStyles.semiMedium(context).copyWith(color: ThemeColors.typography(context), fontWeight: FontWeight.bold)),
                  ColumnDivider(space: spaceVeryNear),
                  CText(text: postDescription),
                ],
              ),
            ),
            ColumnDivider(space: spaceMid),
            Row(
              children: [
                Expanded(child: CText(text: context.tr('dashboard_pages.posts_section_title'), style: TextStyles.semiLarge(context).copyWith(fontWeight: FontWeight.bold))),
                CText(
                  text: context.tr('dashboard_pages.posts_see_all'),
                  maxLines: 1,
                  onTap: () => startScreenSwipe(context, const PostsScreen()),
                )
              ],
            ),
            ColumnDivider(space: spaceNear),
            _postListLayout(context, provider),
          ],
        );
      },
    );
  }

  Widget _postListLayout(BuildContext context, PostProvider provider) {
    if (provider.state == ProviderState.LOADING || provider.state == ProviderState.INITIAL) {
      return const OnLoadingState(useWideLayout: true);
    }
    if (provider.state == ProviderState.FAILED) {
      return OnFailedState(
        description: context.tr('dashboard_pages.posts_failed_description'),
        onTap: () => provider.loadPosts(context, refresh: true),
      );
    }
    if (provider.state == ProviderState.EMPTY) {
      return OnEmptyState(
        description: context.tr('dashboard_pages.posts_empty_description'),
        onTap: () => provider.loadPosts(context, refresh: true),
      );
    }
    return Column(children: provider.postsDashboard.take(3).map((post) => Padding(padding: EdgeInsets.only(bottom: paddingNear), child: PostCard(post: post))).toList());
  }
}

