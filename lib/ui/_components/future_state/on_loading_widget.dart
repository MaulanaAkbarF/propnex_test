import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constant_values/constant_asset.dart';
import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/services/http_services/http_config.dart';
import '../../../../core/utilities/functions/logger_func.dart';
import '../../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../../ui/_components/media/media_widgets.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';

class OnLoadingState extends StatefulWidget {
  final String? response;
  final bool showProgress;
  final bool showButton;
  final bool useWideLayout;
  final EdgeInsets? padding;
  final double? wideLayoutHeight;
  final Color? backgroundColor;
  final MainAxisAlignment? mainAxisAlignment;
  final VoidCallback? onBack;
  final VoidCallback? onRefresh;

  const OnLoadingState({
    super.key,
    this.response,
    this.showProgress = false,
    this.showButton = true,
    this.useWideLayout = false,
    this.padding,
    this.wideLayoutHeight,
    this.backgroundColor,
    this.mainAxisAlignment,
    this.onBack,
    this.onRefresh,
  });

  @override
  OnLoadingStateWidgetState createState() => OnLoadingStateWidgetState();
}

class OnLoadingStateWidgetState extends State<OnLoadingState> {
  Timer? _debounceTimer;
  bool _showButtons = false;

  @override
  void initState() {
    super.initState();
    _startDebounceTimer();
  }

  void _startDebounceTimer() => _debounceTimer = Timer(Duration(seconds: 20), () => mounted ? setState(() => _showButtons = true) : null);

  @override
  void dispose() {
    clog('OnLoadingState Disposed');
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // color: widget.backgroundColor ?? ThemeColors.secondary(context).withValues(alpha: .5),
      color: widget.backgroundColor?.withValues(alpha: .6) ?? Colors.transparent,
      child: SizedBox(
        child: Center(
          child: Column(
            mainAxisAlignment: widget.mainAxisAlignment != null
                ? widget.mainAxisAlignment!
                : widget.useWideLayout ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              if (widget.useWideLayout)...[
                _wideLayout(context)
              ] else ...[ _regularLayout(context)],
            ],
          ),
        ),
      ),
    );
  }

  Widget _regularLayout(BuildContext context){
    return Container(
      width: _showButtons ? getMediaQueryWidth(context) * .52 : 120,
      height: widget.showButton && _showButtons ? getMediaQueryHeight(context) * .2 : 120,
      padding: widget.padding ?? EdgeInsets.all(paddingMid),
      decoration: BoxDecoration(color: ThemeColors.primary(context), borderRadius: BorderRadiusGeometry.circular(radiusTriangle * 1.4)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                constraints: BoxConstraints(minWidth: iconBtnBig * 1.3, minHeight: iconBtnBig * 1.3),
                color: Colors.white,
                strokeWidth: 1.8,
              ),
              ColumnDivider(space: spaceNear),
              ClipRRect(borderRadius: BorderRadiusGeometry.circular(radiusCircle), child: loadDefaultAppLogoSVG(sizeLogo: iconBtnMid * 1.3)),
            ],
          ),
          ColumnDivider(space: spaceVeryNear),

          if (widget.showProgress)...[
            Consumer<DioLoadingProvider>(
              builder: (context, provider, child) {
              return Expanded(
                child: CText(
                  text: widget.response != null ? widget.response! : _showButtons
                    ? '${context.tr('card_loadingstate.loading_longer_title')} ${provider.progressType} ${provider.progressPercentage}%'
                    : '${provider.progressType.isNotEmpty ? provider.progressType : context.tr('card_loadingstate.loading_title')} ${provider.progressPercentage}%',
                  align: TextAlign.center,
                  maxLines: 2,
                  style: TextStyles.medium(context).copyWith(color: Colors.white)
                ),
              );
            }),
          ],
          if (!widget.showProgress)...[
            CText(text:
              widget.response != null ? widget.response! : _showButtons
                ? context.tr('card_loadingstate.loading_longer_title')
                : context.tr('card_loadingstate.loading_title'),
              align: TextAlign.center,
              maxLines: 2,
              style: TextStyles.medium(context).copyWith(color: Colors.white)
            )
          ],
          if (widget.showButton && _showButtons) ...[
            ColumnDivider(space: spaceNear),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: CText(text: context.tr('button_global.close'), style: TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                      align: TextAlign.center,  maxLines: 1, onTap: () => widget.onBack != null ? widget.onBack!() : Navigator.maybePop(context)),
                ),
                if (widget.onRefresh != null)...[
                  RowDivider(space: spaceVeryNear),
                  Expanded(
                    child: CText(text: context.tr('button_global.refresh'), style: TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        align: TextAlign.center, maxLines: 1, onTap: () => widget.onRefresh ?? Navigator.maybePop(context)),
                  ),
                ]
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _wideLayout(BuildContext context){
    return Container(
      height: widget.wideLayoutHeight ?? 200,
      padding: widget.padding ?? EdgeInsets.all(paddingMid),
      decoration: BoxDecoration(
        color: ThemeColors.onSurface(context), 
        borderRadius: BorderRadiusGeometry.circular(radiusTriangle),
        boxShadow: [
          BoxShadow(
            color: ThemeColors.primaryLowFillTransparent(context),
            offset: const Offset(0, 3),
            blurRadius: shadowBlurHigh,
            spreadRadius: shadowSpreadHigh
          )
        ]
      ),
      child: Stack(
        children: [
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  constraints: BoxConstraints(minWidth: iconBtnBig * 1.8, minHeight: iconBtnBig * 1.8),
                  color: ThemeColors.primary(context),
                  backgroundColor: ThemeColors.secondaryRevert(context),
                  strokeWidth: 2.4,
                ),
                ColumnDivider(space: spaceNear),
                ClipRRect(borderRadius: BorderRadiusGeometry.circular(radiusCircle), child: loadImageAssetSVG(
                  path: iconLogoNoBgSVG,
                  width: iconBtnBig,
                  height: iconBtnBig,
                  colorFilter: ColorFilter.mode(ThemeColors.primary(context), BlendMode.srcIn)
                )),
              ],
            ),
          ),
          if (widget.showProgress)...[
            Consumer<DioLoadingProvider>(
              builder: (context, provider, child) {
                return Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: CText(
                    text: widget.response != null ? widget.response! : _showButtons
                      ? '${context.tr('card_loadingstate.loading_longer_title')} ${provider.progressType} ${provider.progressPercentage}%'
                      : '${provider.progressType.isNotEmpty ? provider.progressType : context.tr('card_loadingstate.loading_title')} ${provider.progressPercentage}%',
                    align: TextAlign.center,
                    maxLines: 2,
                    style: TextStyles.medium(context).copyWith(color: ThemeColors.typographyVeryHighContrast(context).withValues(alpha: .5))
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }
}