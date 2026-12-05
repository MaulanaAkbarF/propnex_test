import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../core/constant_values/constant_enum.dart';
import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/state_management/providers/post/post_provider.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../_components/custom_scaffold/custom_scaffold.dart';
import '../../_components/custom_text/custom_text.dart';
import '../../_components/divider/custom_divider.dart';
import '../../_components/future_state/on_empty_state.dart';
import '../../_components/future_state/on_failed_state.dart';
import '../../_components/future_state/on_loading_widget.dart';
import '../../_components/media/post_card.dart';
import '../../_components/textfield/textfield_form/regular_form.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  final RefreshController _refreshController = RefreshController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = PostProvider.read(context);
      if (provider?.postsState == ProviderState.INITIAL) provider?.loadPosts(context);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      if (value.trim().isEmpty) {
        PostProvider.read(context)?.clearSearch();
      } else {
        PostProvider.read(context)?.searchPosts(context, value);
      }
    });
  }

  Future<void> _onRefresh() async {
    final provider = PostProvider.read(context);
    final isSearching = _searchController.text.trim().isNotEmpty;
    if (!isSearching) {
      await provider?.loadPosts(context, refresh: true);
    } else {
      await provider?.searchPosts(context, _searchController.text, refresh: true);
    }
    if (!mounted) return;
    final hasFailed = isSearching ? provider?.searchState == ProviderState.FAILED : provider?.postsState == ProviderState.FAILED;
    if (hasFailed) {
      _refreshController.refreshFailed();
    } else {
      _refreshController.refreshCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      appBar: AppBar(
        title: CText(text: context.tr('dashboard_pages.posts_title'), style: TextStyles.semiLarge(context).copyWith(fontWeight: FontWeight.bold)),
      ),
      padding: EdgeInsets.zero,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(paddingPageMid, paddingMid, paddingPageMid, 0),
            child: RegularTextField(
              controller: _searchController,
              hintText: context.tr('dashboard_pages.posts_search_hint'),
              enableFirstCapitalize: false,
              textInputAction: TextInputAction.search,
              prefixIcon: Icon(Icons.search, color: ThemeColors.typographyLowContrast(context)),
              suffixIcon: Icon(Icons.close, color: ThemeColors.typographyLowContrast(context)),
              suffixOnTap: () {
                _searchController.clear();
                _onSearchChanged('');
              },
              onChanged: _onSearchChanged,
              containerRadius: radiusCircle,
            ),
          ),
          ColumnDivider(space: paddingNear),
          Expanded(
            child: Consumer<PostProvider>(
              builder: (context, provider, child) {
                final query = _searchController.text.trim();
                final state = query.isEmpty ? provider.postsState : provider.searchState;
                final posts = query.isEmpty ? provider.posts : provider.searchResults;
                return SmartRefresher(
                  controller: _refreshController,
                  enablePullDown: true,
                  enablePullUp: false,
                  onRefresh: _onRefresh,
                  header: ClassicHeader(
                    idleText: context.tr('card_loadingstate.paginator_pulltorefresh'),
                    releaseText: context.tr('card_loadingstate.paginator_releasetorefresh'),
                    refreshingText: context.tr('layout_widgets.refreshing_page'),
                    completeText: context.tr('layout_widgets.refreshing_page'),
                    failedText: context.tr('card_loadingstate.paginator_loadfailed'),
                    textStyle: TextStyles.small(context).copyWith(color: ThemeColors.secondary(context)),
                  ),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(paddingPageMid, 0, paddingPageMid, paddingPageMid),
                    children: [
                      if (state == ProviderState.INITIAL || state == ProviderState.LOADING)
                        const OnLoadingState(useWideLayout: true)
                      else if (state == ProviderState.FAILED)
                        OnFailedState(
                          description: context.tr('dashboard_pages.posts_failed_description'),
                          onTap: () => _onRefresh(),
                        )
                      else if (state == ProviderState.EMPTY)
                        OnEmptyState(
                          description: context.tr('dashboard_pages.posts_empty_description'),
                          onTap: () => _onRefresh(),
                        )
                      else ...posts.map((post) => Padding(
                        padding: EdgeInsets.only(bottom: paddingNear),
                        child: PostCard(post: post),
                      )),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
