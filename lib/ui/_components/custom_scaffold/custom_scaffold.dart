import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constant_values/constant_asset.dart';
import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../../core/utilities/extensions/primitive_data/string_ext.dart';
import '../../../../core/utilities/extensions/widget/background_ext.dart';
import '../../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../../ui/_components/media/media_widgets.dart';
import '../custom_text/custom_text.dart';

class CustomScaffold extends StatelessWidget {
  final AppBar? appBar;
  final SliverAppBar? sliverAppBar;
  final Widget? drawer;
  final Widget body;
  final Widget? bottomNavigation;
  final bool? canPop;
  final Color? backgroundColor;
  final Color? backColor;
  final Color? fullScreenTextColor;
  final bool? useOnlyTopSafeArea;
  final bool? useSafeArea;
  final bool? useExtension;
  final bool? avoidBottomInset;
  final bool? useFullScreen;
  final bool showBackButton;
  final bool showBackgroundLogo;
  final bool enableCapitalize;
  final String? appBarText;
  final EdgeInsets? padding;
  final TextStyle? titleBodyStyle;
  final ScrollPhysics? physics;
  final Widget? floatingActionButton;
  final PopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  const CustomScaffold({
    super.key,
    this.appBar,
    this.sliverAppBar,
    this.drawer,
    required this.body,
    this.bottomNavigation,
    this.canPop,
    this.backgroundColor,
    this.backColor,
    this.fullScreenTextColor,
    this.useOnlyTopSafeArea,
    this.useSafeArea,
    this.useExtension,
    this.avoidBottomInset = true,
    this.useFullScreen,
    this.showBackButton = true,
    this.showBackgroundLogo = false,
    this.enableCapitalize = true,
    this.padding,
    this.appBarText,
    this.titleBodyStyle,
    this.physics,
    this.floatingActionButton,
    this.onPopInvokedWithResult,
  });

  @override
  Widget build(BuildContext context) {
    Widget bodyWidget = body;
    if ((useExtension ?? false) && showBackgroundLogo) {
      bodyWidget = bodyWidget.gradientBackground(context: context).dismissKeyboardOnTap(context);
    } else if (useExtension ?? false) {
      bodyWidget = bodyWidget.dismissKeyboardOnTap(context);
    }

    if ((useFullScreen != null) && useFullScreen == true){
      return PopScope(
        canPop: canPop ?? true,
        onPopInvokedWithResult: onPopInvokedWithResult,
        child: Consumer<AppearanceSettingProvider>(
          builder: (context, provider, child) {
            return Scaffold(
              resizeToAvoidBottomInset: avoidBottomInset,
              backgroundColor: backgroundColor ?? Colors.transparent,
              body: Stack(
                alignment: Alignment.topCenter,
                children: [
                  _buildBody(provider, bodyWidget),
                  Padding(
                    padding: EdgeInsets.only(top: Platform.isIOS ? getMediaQueryStatusBarHeight(context) : getMediaQueryStatusBarHeight(context) * .8),
                    child: Row(
                      children: [
                        if (showBackButton)...[
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: SizedBox(
                              child: Padding(
                                padding: const EdgeInsets.all(paddingMid * 1.3),
                                child: loadImageAssetSVG(path: iconBack, width: iconBtnMid, height: iconBtnMid),
                              ),
                            ),
                          ),
                        ],
                        CText(
                          text: (enableCapitalize == true ? appBarText?.capitalizeFirstWord : appBarText) ?? "",
                          style: titleBodyStyle,
                        )
                      ],
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: bottomNavigation,
              floatingActionButton: floatingActionButton,
            );
          },
        ),
      );
    } else if (appBar != null) {
      return PopScope(
        canPop: canPop ?? true,
        onPopInvokedWithResult: onPopInvokedWithResult,
        child: Consumer<AppearanceSettingProvider>(
          builder: (context, provider, child) {
            return Scaffold(
              appBar: appBar,
              drawer: drawer,
              resizeToAvoidBottomInset: avoidBottomInset,
              backgroundColor: backgroundColor ?? (provider.trueBlack && Theme.of(context).brightness == Brightness.dark ? Colors.black : ThemeColors.onSurface(context)),
              body: _buildBody(provider, bodyWidget),
              bottomNavigationBar: bottomNavigation,
              floatingActionButton: floatingActionButton,
            );
          },
        ),
      );
    } else if (sliverAppBar != null) {
      return PopScope(
        canPop: canPop ?? true,
        onPopInvokedWithResult: onPopInvokedWithResult,
        child: Consumer<AppearanceSettingProvider>(
          builder: (context, provider, child) {
            return Scaffold(
              drawer: drawer,
              resizeToAvoidBottomInset: avoidBottomInset,
              backgroundColor: backgroundColor ?? (provider.trueBlack && Theme.of(context).brightness == Brightness.dark ? Colors.black : ThemeColors.onSurface(context)),
              body: NestedScrollView(
                physics: physics,
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [sliverAppBar!];
                },
                body: _buildBody(provider, bodyWidget),
              ),
              bottomNavigationBar: bottomNavigation,
              floatingActionButton: floatingActionButton,
            );
          },
        ),
      );
    } else {
      return PopScope(
        canPop: canPop ?? true,
        onPopInvokedWithResult: onPopInvokedWithResult,
        child: Consumer<AppearanceSettingProvider>(
          builder: (context, provider, child) {
            return Scaffold(
              drawer: drawer,
              resizeToAvoidBottomInset: avoidBottomInset,
              backgroundColor: backgroundColor ?? (provider.trueBlack && Theme.of(context).brightness == Brightness.dark ? Colors.black : ThemeColors.onSurface(context)),
              body: _buildBody(provider, bodyWidget),
              bottomNavigationBar: bottomNavigation,
              floatingActionButton: floatingActionButton,
            );
          },
        ),
      );
    }
  }

  Widget _buildBody(AppearanceSettingProvider provider, Widget bodyWidget) {
    if (useSafeArea != null && useSafeArea!) {
      return provider.isSafeArea.condition
        ? SafeArea(
          top: useOnlyTopSafeArea != null && useOnlyTopSafeArea! ? false : true,
          child: Padding(padding: padding ?? const EdgeInsets.symmetric(horizontal: paddingPageMid), child: bodyWidget))
        : Padding(padding: padding ?? const EdgeInsets.symmetric(horizontal: paddingPageMid), child: bodyWidget);
    }
    return Padding(padding: padding ?? const EdgeInsets.symmetric(horizontal: paddingPageMid), child: bodyWidget);
  }
}