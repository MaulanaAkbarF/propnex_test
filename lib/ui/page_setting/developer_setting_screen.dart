import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../core/utilities/functions/media_query_func.dart';
import '../../core/services/http_services/global_url.dart';
import '../../core/state_management/providers/_settings/dev_mode_provider.dart';
import '../../core/state_management/providers/auth/user_provider.dart';
import '../../core/utilities/extensions/reference_data/map_type_data_ext.dart';
import '../../core/utilities/functions/system_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../../core/utilities/theme_configs/themecolors.dart';
import '../_components/button/button_progress/animation_progress.dart';
import '../_components/button/button_settings/regular_button.dart';
import '../_components/custom_scaffold/custom_appbar.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_text/custom_text.dart';
import '../_components/divider/custom_divider.dart';
import '../_components/textfield/textfield_form/animate_form.dart';

bool onSeeingFullProfileData = false;

class DevSettingScreen extends StatelessWidget {
  const DevSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await DevModeProvider.read(context).initData(false);
    });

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
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.dev_header'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      useSafeArea: true,
      useExtension: true,
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.dev_header'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    return Consumer<DevModeProvider>(
      builder: (context, provider, child) {
      return ListView(
        shrinkWrap: true,
        children: [
          Container(
            padding: EdgeInsets.all(paddingMid),
            decoration: BoxDecoration(
              color: ThemeColors.primaryLowFillTransparent(context),
              borderRadius: BorderRadius.circular(radiusTriangle),
              // border: Border.all(color: ThemeColors.primary(context).withValues(alpha: .5))
            ),
            child: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CText(text: context.tr('setting_pages.dev_active_endpoint'), style: TextStyles.medium(context).copyWith(fontWeight: FontWeight.w600)),
                    ColumnDivider(),
                    AnimateTextField(
                      labelText: context.tr('setting_pages.dev_current_active_endpoint'),
                      inputStyle: TextStyles.semiMedium(context).copyWith(fontFamily: 'monospace'),
                      controller: provider.tecActiveEndpoint,
                      shadowColor: ThemeColors.surface(context),
                      minLines: 1,
                      maxLines: 5,
                      borderAnimationColor: ThemeColors.primary(context),
                    ),
                    ColumnDivider(),
                    Row(
                      children: [
                        Expanded(
                          child: AnimateProgressButton(
                            labelButton: context.tr('setting_pages.dev_apply'),
                            labelProgress: context.tr('setting_pages.dev_process'),
                            height: heightMid * 1.1,
                            containerRadius: radiusSquare,
                            enable: provider.tecActiveEndpoint.text != ApiService.mainEndpoint && provider.tecActiveEndpoint.text != ApiService.devEndpoint,
                            useShadow: false,
                            showLoading: false,
                            onTap: () async => DevModeProvider.read(context).setNewEndpoint()
                          ),
                        ),
                        RowDivider(),
                        Tooltip(
                          message: context.tr('setting_pages.dev_tooltip_prod'),
                          child: IconButton(
                            icon: Icon(Icons.http, size: iconBtnMid),
                            style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.successVeryLowContrast(context))),
                            onPressed: () async => await DevModeProvider.read(context).restoreMainEndpoint(context)
                          ),
                        ),
                        RowDivider(),
                        Tooltip(
                          message: context.tr('setting_pages.dev_tooltip_staging'),
                          child: IconButton(
                            icon: Icon(Icons.http, size: iconBtnMid),
                            style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.redVeryLowContrast(context))),
                            onPressed: () async => await DevModeProvider.read(context).restoreDevEndpoint(context)
                          ),
                        ),
                        RowDivider(),
                        Tooltip(
                          message: context.tr('setting_pages.dev_tooltip_custom'),
                          child: IconButton(
                            icon: Icon(Icons.code_rounded, size: iconBtnMid),
                            style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.infoLowFillTransparent(context))),
                            onPressed: () => DevModeProvider.read(context).restoreCustomEndpoint(context)
                          ),
                        ),
                      ],
                    )
                  ],
                );
              }
            ),
          ),
          ColumnDivider(),
          SettingMenuDropdown(
            labelButton: context.tr('setting_pages.dev_static_endpoint'),
            containerColor: ThemeColors.primary(context),
            containerOpacity: .1,
            useSwitch: true,
            valueSwitch: DevModeProvider.watch(context).staticEndpoint,
            onChangedSwitch: (bool? newValue) => newValue != null ? DevModeProvider.read(context).setStaticEndpoint(newValue) : null,
          ),
          ColumnDivider(),
          SettingMenuDropdown(
            labelButton: context.tr('setting_pages.dev_init_dev_mode'),
            containerColor: ThemeColors.primary(context),
            containerOpacity: .1,
            useSwitch: true,
            valueSwitch: DevModeProvider.watch(context).initDevModeValue,
            onChangedSwitch: (bool? newValue) => newValue != null ? DevModeProvider.read(context).setDevModeActivation(newValue) : null,
          ),
          ColumnDivider(),
          SettingMenuDropdown(
            labelButton: context.tr('setting_pages.dev_demo_mode'),
            containerColor: ThemeColors.primary(context),
            containerOpacity: .1,
            useSwitch: true,
            valueSwitch: DevModeProvider.watch(context).isDemoMode,
            onChangedSwitch: (bool? newValue) => DevModeProvider.read(context).toggleDemoMode(),
          ),
          ColumnDivider(),
          SettingMenuDropdown(
            labelButton: context.tr('setting_pages.dev_hybrid_gmaps'),
            containerColor: ThemeColors.primary(context),
            containerOpacity: .1,
            useSwitch: true,
            valueSwitch: DevModeProvider.watch(context).googleMapsImplementation,
            onChangedSwitch: (bool? newValue) => newValue != null ? DevModeProvider.read(context).setGoogleMapsImplementation(newValue) : null,
          ),
          ColumnDivider(),
          SettingMenuDropdown(
            labelButton: context.tr('setting_pages.dev_hybrid_webview'),
            containerColor: ThemeColors.primary(context),
            containerOpacity: .1,
            useSwitch: true,
            valueSwitch: DevModeProvider.watch(context).hybridWebview,
            onChangedSwitch: (bool? newValue) => newValue != null ? DevModeProvider.read(context).setHybridWebview(newValue) : null,
          ),
          ColumnDivider(),
          Container(
            padding: EdgeInsets.all(paddingMid),
            decoration: BoxDecoration(
              color: ThemeColors.primaryLowFillTransparent(context),
              borderRadius: BorderRadius.circular(radiusTriangle),
              // border: Border.all(color: ThemeColors.primary(context).withValues(alpha: .5))
            ),
            child: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: CText(text: onSeeingFullProfileData ? context.tr('setting_pages.dev_full_profile') : 'Auth Token (${ UserProvider.read(context)?.user?.name ?? 'Pengguna'})', style: TextStyles.medium(context).copyWith(fontWeight: FontWeight.w600))),
                        CText(text: onSeeingFullProfileData ? context.tr('setting_pages.dev_hide') : context.tr('setting_pages.dev_view_profile'), style: TextStyles.medium(context).copyWith(color: ThemeColors.primary(context), fontWeight: FontWeight.w600), onTap: (){
                          setState(() => onSeeingFullProfileData = !onSeeingFullProfileData);
                        }),
                      ],
                    ),
                    ColumnDivider(),
                    if (!onSeeingFullProfileData)...[
                      CText(text: UserProvider.read(context)?.auth?.token ?? context.tr('setting_pages.dev_no_token'), align: TextAlign.left, style: TextStyles.small(context).copyWith(
                        color: ThemeColors.typographyVeryHighContrast(context),
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace'
                      )),
                      ColumnDivider(),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.copy_rounded, size: iconBtnMid),
                            style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.infoLowFillTransparent(context))),
                            onPressed: () => copyText(
                              context,
                              UserProvider.read(context)?.auth?.token ?? context.tr('setting_pages.dev_no_token'),
                              response: context.tr('setting_pages.dev_token_copied')
                            )
                          ),
                          RowDivider(),
                          IconButton(
                            icon: Icon(Icons.share, size: iconBtnMid),
                            style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.primaryLowFillTransparent(context))),
                            onPressed: () => shareContent(
                              context,
                              UserProvider.read(context)?.auth?.token ?? context.tr('setting_pages.dev_no_token'),
                            ),
                          ),
                        ],
                      ),
                      ColumnDivider(space: spaceMid),
                      CText(text: 'UUID (${ UserProvider.read(context)?.user?.name ?? 'Pengguna'})', style: TextStyles.medium(context).copyWith(fontWeight: FontWeight.w600)),
                      ColumnDivider(),
                      CText(text: UserProvider.read(context)?.auth?.user.uuid ?? context.tr('setting_pages.dev_uuid_unavailable'), align: TextAlign.left, style: TextStyles.small(context).copyWith(
                        color: ThemeColors.typographyVeryHighContrast(context),
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace'
                      )),
                      ColumnDivider(),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.copy_rounded, size: iconBtnMid),
                            style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.infoLowFillTransparent(context))),
                            onPressed: () => copyText(
                              context,
                              UserProvider.read(context)?.auth?.user.uuid ?? context.tr('setting_pages.dev_uuid_unavailable'),
                              response: context.tr('setting_pages.dev_uuid_copied')
                            )
                          ),
                          RowDivider(),
                          IconButton(
                            icon: Icon(Icons.share, size: iconBtnMid),
                            style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.primaryLowFillTransparent(context))),
                            onPressed: () => shareContent(
                              context,
                              UserProvider.read(context)?.auth?.user.uuid ?? context.tr('setting_pages.dev_uuid_unavailable'),
                            ),
                          ),
                        ],
                      )
                    ] else ...[
                      CText(text: UserProvider.read(context)?.auth?.toJson().toJsonStyle ?? context.tr('setting_pages.dev_no_data'), maxLines: 100, align: TextAlign.left, style: TextStyles.small(context).copyWith(
                        color: ThemeColors.typographyVeryHighContrast(context),
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace'
                      )),
                    ]
                  ],
                );
              }
            ),
          ),
          ColumnDivider(),
        ]);
      },
    );
  }
}
