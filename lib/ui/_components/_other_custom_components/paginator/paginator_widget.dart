import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../../core/constant_values/_setting_value/constant_log_app.dart';
import '../../../../../core/constant_values/constant_asset.dart';
import '../../../../../core/constant_values/constant_enum.dart';
import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../../core/utilities/functions/add_logs_func.dart';
import '../../../../../core/utilities/functions/logger_func.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../custom_page_animation/staggered_list.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';
import '../../future_state/on_empty_center_layout.dart';
import '../../future_state/on_empty_state.dart';
import '../../future_state/on_failed_state.dart';
import '../../future_state/on_loading_widget.dart';
import '../../future_state/on_no_more_data_paginator_state.dart';

class PaginatorPage<T> extends StatefulWidget {
  final int limit;
  final bool paginated;
  final List<Widget> prefixChildren;
  final Future<List<T>> Function(int page, int limit) future;
  final Widget Function(int index, T? item, List<T> total) itemBuilder;
  final Widget? loadingFooter;
  final Widget? noMoreDataFooter;
  final Clip? clipBehavior;
  final EdgeInsets? padding;
  final PaginatorEmptyType? type;
  final ProviderState? cases;
  final bool useStaggeredAnimation;

  const PaginatorPage({
    super.key,
    required this.future,
    required this.itemBuilder,
    this.paginated = true,
    this.prefixChildren = const [],
    this.limit = 10,
    this.padding,
    this.loadingFooter,
    this.noMoreDataFooter,
    this.clipBehavior,
    this.type,
    this.cases,
    this.useStaggeredAnimation = true
  });

  @override
  State<PaginatorPage<T>> createState() => PaginatorPageState<T>();
}

class PaginatorPageState<T> extends State<PaginatorPage<T>> with AutomaticKeepAliveClientMixin {
  final List<T> data = [];
  int _page = 1;
  bool loading = true;
  bool _hasFailed = false;
  final RefreshController refreshController = RefreshController();
  final ValueNotifier<bool> _isPullingUp = ValueNotifier<bool>(false);

  @override
  void initState() {
    loadData(true);
    super.initState();
  }

  @override
  void dispose() {
    _isPullingUp.dispose();
    refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final bool showSkeleton = loading && data.isEmpty;
    final int itemCount = showSkeleton ? 8 : data.length;
    Widget body = ListView(
      padding: widget.padding,
      clipBehavior: widget.clipBehavior ?? Clip.hardEdge,
      children: [
        ...widget.prefixChildren.map((child) => Skeleton.keep(child: child)),
        ...List.generate(itemCount, (index) {
          final childWidget = Skeletonizer(
            enabled: showSkeleton,
            enableSwitchAnimation: true,
            child: widget.itemBuilder.call(
              index,
              showSkeleton ? null : data[index],
              showSkeleton ? [] : data,
            ),
          );
          if (showSkeleton) return childWidget;

          if (widget.useStaggeredAnimation) {
            return StaggeredListItem(
              key: ValueKey('staggered_${data[index].hashCode}_$index'),
              index: index,
              delayMs: 50,
              duration:  const Duration(milliseconds: 300),
              child: childWidget,
            );
          }
          return childWidget;
        }),
      ],
    );

    if (_hasFailed && data.isEmpty) {
      body = ListView(
        padding: widget.padding ?? EdgeInsets.symmetric(horizontal: paddingPageMid, vertical: paddingNear),
        children: [
          ...widget.prefixChildren,
          OnFailedState(onTap: () => loadData(true)),
        ],
      );
    }

    final refresher = SmartRefresher(
      controller: refreshController,
      onLoading: loadData,
      onRefresh: () => loadData(true),
      enablePullUp: widget.paginated,
      header: _buildCustomHeader(),
      footer: _buildCustomFooter(),
      child: body,
    );

    if (RefreshConfiguration.of(context) != null) {
      return RefreshConfiguration.copyAncestor(
        context: context,
        hideFooterWhenNotFull: false,
        shouldFooterFollowWhenNotFull: (mode) => true,
        enableLoadingWhenNoData: true,
        child: refresher,
      );
    }

    return RefreshConfiguration(
      hideFooterWhenNotFull: false,
      shouldFooterFollowWhenNotFull: (mode) => true,
      enableLoadingWhenNoData: true,
      child: refresher,
    );
  }

  Widget _buildCustomHeader() {
    return CustomHeader(
      refreshStyle: RefreshStyle.Follow,
      builder: (context, mode) {
        if (mode == RefreshStatus.idle) {
          return _buildPullToRefreshLayout(context.tr('card_loadingstate.paginator_pulltorefresh'), true, mode);
        } else if (mode == RefreshStatus.canRefresh) {
          return _buildPullToRefreshLayout(context.tr('card_loadingstate.paginator_releasetorefresh'), true, mode);
        } else if (mode == RefreshStatus.completed) {
          return _buildPullToRefreshLayout(context.tr('layout_widgets.refreshing_page'), false, mode);
        } else if (mode == RefreshStatus.failed) {
          return _buildPullToRefreshLayout(context.tr('card_loadingstate.paginator_loadfailed'), false, mode);
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildPullToRefreshLayout(String text, bool showLoading, RefreshStatus? mode){
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (showLoading == true)...[
          LoadingAnimationWidget.waveDots(color: ThemeColors.primary(context), size: iconBtnMid),
          RowDivider(),
        ],
        CText(text: text)
      ],
    );
  }

  Widget _buildCustomFooter() {
    return CustomFooter(
      height: 140,
      loadStyle: LoadStyle.ShowWhenLoading,
      onOffsetChange: (offset) {
        final pulling = offset > 0;
        if (_isPullingUp.value != pulling) {
          _isPullingUp.value = pulling;
        }
      },
      builder: (BuildContext context, LoadStatus? mode) {
        Widget body;
        if (mode == LoadStatus.idle) {
          return ValueListenableBuilder<bool>(
            valueListenable: _isPullingUp,
            builder: (context, isPulling, child) {
              if (!isPulling) return const SizedBox.shrink();
              return Padding(
                padding: widget.padding ?? EdgeInsets.symmetric(horizontal: paddingPageMid, vertical: paddingNear),
                child: Center(child: CText(text: context.tr('card_loadingstate.paginator_pulltorefresh'))),
              );
            },
          );
        } else if (mode == LoadStatus.canLoading) {
          body = CText(text: context.tr('card_loadingstate.paginator_releasetorefresh'));
        } else if (mode == LoadStatus.loading) {
          body = widget.loadingFooter ?? const OnLoadingState(useWideLayout: true);
        } else if (mode == LoadStatus.failed) {
          body = CText(text: context.tr('card_loadingstate.paginator_loadfailed'));
        } else {
          if (widget.cases != null){
            switch (widget.cases){
              case ProviderState.CASE2: body = data.isNotEmpty ? _onNoMoreDataLayout() : OnEmptyCenterLayout(
                title: context.tr('layout_widgets.payout_empty_title'),
                description: context.tr('layout_widgets.payout_empty_desc'),
                path: iconLogoSVG,
                padding: EdgeInsets.fromLTRB(paddingVeryFar, paddingVeryFar * 3, paddingVeryFar, paddingVeryFar)
              );
              default: body = widget.noMoreDataFooter ?? _onNoMoreDataLayout();
            }
          } else {
            if (data.isNotEmpty){
              body = widget.noMoreDataFooter ?? _onNoMoreDataLayout();
            } else {
              switch (widget.type){
                case PaginatorEmptyType.INCOMING_ORDER: body = OnEmptyState();
                case PaginatorEmptyType.PROMO_EMPTY: body = OnEmptyState(description: context.tr('layout_widgets.promo_empty_desc'));
                case PaginatorEmptyType.HISTORY_ONPROGESS: body = OnEmptyState(description: context.tr('layout_widgets.history_progress_empty_desc'));
                case PaginatorEmptyType.HISTORY_COMPLETED: body = OnEmptyState();
                case PaginatorEmptyType.HISTORY_SCHEDULED: body = OnEmptyState(description: context.tr('layout_widgets.history_scheduled_empty_desc'));
                case PaginatorEmptyType.GUEST_MODE: body = OnNoMoreDataPaginatorState(response: "Masuk atau daftar dulu yuk!", description: "Jelajahi fitur dan gunakan semua layanan sepuasnya, setelah kamu masuk.");
                default: body = widget.noMoreDataFooter ?? _onNoMoreDataLayout();
              }
            }
          }
        }
        return Padding(
          padding: widget.padding ?? EdgeInsets.symmetric(horizontal: paddingPageMid, vertical: paddingNear),
          child: Center(child: body),
        );
      },
    );
  }

  Widget _onNoMoreDataLayout(){
    return OnNoMoreDataPaginatorState(
      response: _page != 1 ? context.tr('card_loadingstate.paginator_nomoredata_title') : null,
      description: _page != 1 ? context.tr('card_loadingstate.paginator_nomoredata_description') : null
    );
  }

  void loadData([bool refresh = false]) async {
    final bool isUserPullToRefresh = refreshController.isRefresh;
    if (refresh) {
      _page = 0;
      refreshController.resetNoData();
      _isPullingUp.value = false;
      _hasFailed = false;
      loading = true;
      setState(() {});
    }
    _page++;
    try {
      final resp = await widget.future.call(_page, widget.limit);
      if (!mounted) return;
      if (isUserPullToRefresh) {
        await Future.delayed(const Duration(milliseconds: 150));
        refreshController.refreshCompleted();
      }
      if (refreshController.isLoading) refreshController.loadComplete();
      loading = false;

      if (mounted) {
        setState(() {
          if (refresh) data.clear();
          _hasFailed = false;
          if (resp.isNotEmpty) {
            int addedCount = 0;
            for (var item in resp) {
              if (!data.contains(item)) {
                data.add(item);
                addedCount++;
              }
            }
            if (addedCount == 0) refreshController.loadNoData();
          } else {
            refreshController.loadNoData();
          }
        });
      }
    } catch (e, s) {
      clog('Gagal loadData: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: 'Paginator error: $e', logs: s.toString());
      if (!mounted) return;
      if (isUserPullToRefresh) refreshController.refreshFailed();
      if (refreshController.isLoading) refreshController.loadFailed();
      loading = false;
      if (mounted) {
        setState(() {
          _hasFailed = data.isEmpty;
        });
      }
    }
  }

  @override
  bool get wantKeepAlive => true;
}
