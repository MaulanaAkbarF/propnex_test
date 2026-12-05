import 'package:boilerplate_2026/core/constant_values/constant_asset.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../../../core/utilities/functions/media_query_func.dart';
import '../../../core/constant_values/constant_enum.dart';
import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/models/post_model/post_data.dart';
import '../../../core/state_management/providers/_utilities/main_navbar_provider.dart';
import '../../../core/state_management/providers/post/post_provider.dart';
import '../../../core/utilities/functions/page_routes_func.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../_components/_other_custom_components/paginator/paginator_widget.dart';
import '../../_components/custom_scaffold/custom_appbar.dart';
import '../../_components/custom_scaffold/custom_scaffold.dart';
import '../../_components/divider/custom_divider.dart';
import '../../_components/media/media_widgets.dart';
import '../../_components/media/post_card.dart';
import '../../_components/textfield/textfield_form/regular_form.dart';
import 'post_form_screen.dart';

class PostsScreen extends StatelessWidget {
  const PostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
      useSafeArea: true,
      useExtension: true,
      padding: EdgeInsets.zero,
      appBar: appBarWidget(
        context: context,
        title: context.tr('dashboard_pages.posts_title'),
        systemOverlayStyle: MainNavbarProvider.watch(context).systemUiOverlayStyle,
        showBackButton: true,
      ),
      body: _bodyWidget(context),
      floatingActionButton: _floatingButton(context),
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      useSafeArea: true,
      padding: EdgeInsets.zero,
      appBar: appBarWidget(
        context: context,
        title: context.tr('dashboard_pages.posts_title'),
        systemOverlayStyle: MainNavbarProvider.watch(context).systemUiOverlayStyle,
        showBackButton: true,
      ),
      body: _bodyWidget(context),
      floatingActionButton: _floatingButton(context),
    );
  }

  Widget _bodyWidget(BuildContext context){
    return Consumer<PostProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: paddingPageMid),
              child: RegularTextField(
                controller: TextEditingController(text: PostProvider.read(context)?.searchQuery),
                hintText: context.tr('dashboard_pages.posts_search_hint'),
                textInputAction: TextInputAction.next,
                suffixIcon: Icon(Icons.cancel, color: ThemeColors.typographyLowContrast(context), size: iconBtnSmall),
                suffixOnTap: () => PostProvider.read(context)?.resetSearch(context, 0),
                onChanged: (value) async => await PostProvider.read(context)?.onSearchChanged(context, value, 0),
                containerRadius: radiusCircle,
              ),
            ),
            ColumnDivider(),
            Expanded(
              child: PaginatorPage<PostData>(
                key: provider.tabBarKey,
                type: PaginatorEmptyType.HISTORY_ONPROGESS,
                useStaggeredAnimation: true,
                future: (page, limit) async {
                  return await provider.getPostsPage(context, page, search: provider.searchQuery);
                },
                itemBuilder: (index, item, data) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: paddingPageMid, vertical: paddingNear),
                  child: PostCard(post: item ?? PostData(id: 0, userId: 0, title: 'Lorem ipsum', body: 'Lorem ipsum dolor sit amet.')),
                )
              ),
            )
          ],
        );
      },
    );
  }

  Widget _floatingButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radiusTriangle * .9),
        boxShadow: [
          BoxShadow(
            color: ThemeColors.primary(context).withValues(alpha: .15),
            offset: const Offset(0, 3),
            blurRadius: shadowBlurHigh * 1.5,
            spreadRadius: shadowSpreadHigh,
          ),
        ],
      ),
      child: FloatingActionButton(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusTriangle * .9)),
        onPressed: () async => startScreenSwipe<PostData>(context, const PostFormScreen()),
        backgroundColor: ThemeColors.primary(context),
        child: loadImageAssetSVG(
          path: iconAdd,
          width: iconBtnBig,
          height: iconBtnBig,
          colorFilter: ColorFilter.mode(ThemeColors.primaryLowFill(context), BlendMode.srcIn),
        ),
      ),
    );
  }
}
