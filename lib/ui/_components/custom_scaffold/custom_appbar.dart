import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constant_values/_setting_value/constant_appearance.dart';
import '../../../../core/constant_values/constant_asset.dart';
import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../../core/utilities/extensions/primitive_data/string_ext.dart';
import '../../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../../ui/_components/media/media_widgets.dart';
import '../button/button_progress/animation_progress.dart';
import '../custom_text/custom_text.dart';
import '../divider/custom_divider.dart';

SliverAppBar sliverAppBarWidget({
  required BuildContext context,
  required String imagePath,
  String? title,
  bool? showAppLogo,
  bool fixedImage = false,
  Color? titleColor,
  Color? backgroundColor,
  Widget? leading,
  List<Widget>? actions,
}) {
  final double expandedHeight = getMediaQueryHeight(context) * .25;
  return SliverAppBar(
    expandedHeight: expandedHeight,
    backgroundColor: backgroundColor ?? (AppearanceSettingProvider.read(context).trueBlack ? ThemeColors.onSurface(context) : Colors.transparent),
    pinned: true,
    floating: false,
    snap: false,
    leading: leading ?? GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(paddingMid * 1.3),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: loadImageAssetSVG(path: iconBack, width: iconBtnMid, height: iconBtnMid,
                colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn)),
          ),
        ),
      )
    ),
    title: showAppLogo != null && showAppLogo ? loadDefaultAppLogoPNG() : title != null
      ? Align(
      alignment: Alignment.centerLeft,
        child: CText(text: title.capitalizeFirstWord, maxLines: 1,
        style: TextStyles.semiGiant(context).copyWith(
          color: titleColor ?? ThemeColors.surface(context),
          fontWeight: FontWeight.bold,
          fontFamily: ListFontType.urbanist.label,
          shadows: [
            Shadow(color: Colors.black, offset: Offset(1, 3), blurRadius: 15),
          ],
        )),
      ) : null,
    actions: actions,flexibleSpace: FlexibleSpaceBar(
    collapseMode: fixedImage ? CollapseMode.none : CollapseMode.parallax,
    background: Stack(
      fit: StackFit.expand,
      children: [
        imagePath.contains('http')
            ? LoadImageNetwork(imageUrl: imagePath, width: getMediaQueryWidth(context), height: expandedHeight, fit: BoxFit.cover)
            : imagePath.contains('assets')
            ? imagePath.contains('svg')
            ? Center(
          child: Padding(
            padding: EdgeInsets.only(top: expandedHeight * 0.3),
            child: loadImageAssetSVG(
              path: imagePath,
              width: getMediaQueryWidth(context),
              height: expandedHeight,
              fit: BoxFit.cover
            ),
          ),
        ) : loadImageAssetPNG(path: imagePath, width: getMediaQueryWidth(context), height: expandedHeight,fit: BoxFit.cover) : loadDefaultAppLogoSVG(),
        // if (!fixedImage)
        //   Container(
        //     decoration: const BoxDecoration(
        //       gradient: LinearGradient(
        //         begin: Alignment.topCenter,
        //         end: Alignment.bottomCenter,
        //         colors: [Colors.transparent, Colors.black54],
        //       ),
        //     ),
        //   ),
      ],
    ),
    title: null,
  ),
  );
}

AppBar appBarWidget({
  required BuildContext context,
  Widget? titleBody,
  TextStyle? titleBodyStyle,
  String? title,
  bool? showAppLogo,
  bool? showBackButton,
  Color? backgroundColor,
  Color? titleColor,
  String? labelButton,
  bool enableButton = true,
  bool enableCapitalize = true,
  bool enableButtonCapitalize = true,
  Function()? onTap,
  Function()? onBackTap,
  TabController? tabController,
  List<Widget>? listTab,
  List<Widget>? actions,
  SystemUiOverlayStyle? systemOverlayStyle,
  void Function(dynamic)? onPopupMenuSelected,
  PopupMenuItemBuilder<dynamic>? popupMenuItemBuilder,
}) {
  return AppBar(
    bottom: tabController != null ? TabBar.secondary(
      labelColor: ThemeColors.surface(context),
      padding: const EdgeInsets.symmetric(horizontal: 0),
      unselectedLabelColor: ThemeColors.surface(context),
      indicatorSize: TabBarIndicatorSize.tab,
      labelStyle: TextStyles.medium(context).copyWith(
        fontWeight: FontWeight.w600,
      ),
      dividerColor: Colors.transparent,
      tabs: listTab ?? [],
    ) : null,
    backgroundColor: backgroundColor ?? (AppearanceSettingProvider.read(context).trueBlack ? ThemeColors.onSurface(context) : Colors.transparent),
    systemOverlayStyle: systemOverlayStyle,
    toolbarHeight: 50,
    elevation: 0,
    scrolledUnderElevation: 0,
    leadingWidth: showBackButton != null && showBackButton ? null : 0,
    // leading: showBackButton != null && showBackButton ? IconButton(
    //   onPressed: () => onBackTap != null ? onBackTap() : Navigator.pop(context),
    //   icon: Icon(Icons.arrow_back, color: ThemeColors.primary(context))) : const SizedBox(),
    leading: showBackButton != null && showBackButton ? GestureDetector(
      onTap: () => onBackTap != null ? onBackTap() : Navigator.pop(context),
      child: SizedBox(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(paddingMid * 2, paddingMid * 1.3, paddingMid * 0.5, paddingMid * 1.3),
          child: loadImageAssetSVG(path: iconBack),
        ),
      ),
    ) : const SizedBox(),
    title: showAppLogo != null && showAppLogo ? Center(child: Padding(padding: const EdgeInsets.only(right: paddingNear),
      child: loadDefaultAppLogoPNG(sizeLogo: 40))) : title != null
      ? Padding(
        padding: showBackButton != null && showBackButton ? EdgeInsets.zero : EdgeInsets.only(left: paddingPageMid * 0.8),
          child: CText(
            text: enableCapitalize == true ? title.capitalizeFirstWord : title,
            style: titleBodyStyle ?? TextStyles.semiLarge(context).copyWith(fontWeight: FontWeight.w600),
          ),
      ) : titleBody,
    titleSpacing: titleBody != null ? 0 : 5,
    actions: actions ?? [
      if (labelButton != null)...[
        SizedBox(
          width: getMediaQueryWidth(context) * .32,
          child: AnimateProgressButton(
            labelButton: labelButton,
            labelProgress: context.tr('button_global.proccess'),
            height: heightShort * 1.3,
            // containerRadius: radiusCircle,
            enableFirstCapitalize: enableButtonCapitalize,
            useShadow: false,
            useArrow: false,
            showLoading: false,
            enable: enableButton,
            onTap: () => onTap != null ? onTap() : Navigator.pop(context),
          ),
        )
      ],
      if (onPopupMenuSelected != null && popupMenuItemBuilder != null)...[
        RowDivider(space: 8),
        PopupMenuButton(
          padding: EdgeInsets.zero,
          position: PopupMenuPosition.over,
          color: ThemeColors.onSurface(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusTriangle)),
          elevation: shadowBlurHigh,
          icon: Icon(Icons.more_vert, color: ThemeColors.surface(context)),
          onSelected: onPopupMenuSelected,
          itemBuilder: popupMenuItemBuilder,
        ),
      ],
      if (labelButton != null || showBackButton != null && showBackButton && onPopupMenuSelected == null
        || showBackButton != null && showBackButton && popupMenuItemBuilder == null
        || showBackButton != null && showBackButton && onPopupMenuSelected == null && popupMenuItemBuilder == null
        || showBackButton != null && showBackButton && onPopupMenuSelected == null && popupMenuItemBuilder == null && labelButton == null
      ) RowDivider(space: labelButton != null ? 20 : 58),
    ],
  );
}