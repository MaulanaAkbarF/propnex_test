import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../../../core/utilities/functions/media_query_func.dart';
import '../../../core/global_values/global_app_info.dart';
import '../../../core/services/firebase/firebase_remote_config.dart';
import '../../../core/utilities/functions/webview_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../../ui/_components/media/media_widgets.dart';
import '../../_components/button/button_progress/animation_progress.dart';
import '../../_components/custom_scaffold/custom_appbar.dart';
import '../../_components/custom_scaffold/custom_scaffold.dart';
import '../../_components/custom_text/custom_text.dart';
import '../../_components/divider/custom_divider.dart';

class OnHasUpdateScreen extends StatelessWidget {
  final bool? showAppBar;
  const OnHasUpdateScreen({super.key, this.showAppBar});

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
      canPop: showAppBar == null || showAppBar == true ? true : false,
      padding: EdgeInsets.all(paddingPageMid),
      appBar: showAppBar == null || showAppBar == true ? appBarWidget(context: context, title: context.tr('global_pages.update_title'), showBackButton: true) : null,
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      useSafeArea: true,
      canPop: showAppBar == null || showAppBar == true ? true : false,
      padding: EdgeInsets.all(paddingPageMid),
      appBar: showAppBar == null || showAppBar == true ? appBarWidget(context: context, title: context.tr('global_pages.update_title'), showBackButton: true) : null,
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.all(paddingMid),
          child: loadImageAssetSVG(path: "assets/image/on_boarding_1.svg", width: getMediaQueryWidth(context), height: getMediaQueryWidth(context) * .7, fit: BoxFit.fill),
        ),
        ColumnDivider(),
        CText(text: context.tr('global_pages.has_update_header'), align: TextAlign.center, style: TextStyles.semiGiant(context).copyWith(fontWeight: FontWeight.bold)),
        ColumnDivider(),
        CText(text: context.tr('global_pages.has_update_description'), align: TextAlign.center, style: TextStyles.medium(context)),
        ColumnDivider(),
        CText(
          text: context.tr('global_pages.update_version_info', namedArgs: {'current': localAppBuildNumber, 'latest': FirebaseRemoteConfigs.latestBuildNumberOnStaging.toString()}),
          align: TextAlign.center,
          style: TextStyles.medium(context).copyWith(
            color: ThemeColors.typographyVeryHighContrast(context),
            fontWeight: FontWeight.bold
          )),
        ColumnDivider(space: spaceFar),
        AnimateProgressButton(
          labelButton: context.tr('global_pages.button_update'),
          onTap: () => launchURL("https://play.google.com/apps/internaltest/4701315833502334053"),
        ),
        ColumnDivider(),
        if (showAppBar == null || showAppBar == true)...[
          AnimateProgressButton(
            labelButton: context.tr('button_global.back'),
            labelButtonStyle: TextStyles.medium(context).copyWith(color: ThemeColors.primary(context), fontWeight: FontWeight.bold),
            containerColor: ThemeColors.primaryLowFill(context),
            useShadow: false,
            onTap: () => Navigator.pop(context),
          )
        ]
      ],
    );
  }
}
