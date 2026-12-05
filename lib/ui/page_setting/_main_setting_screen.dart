import 'package:boilerplate_2026/ui/page_main/profile/profile_screen.dart';
import 'package:boilerplate_2026/ui/page_setting/permission_setting_screen.dart';
import 'package:boilerplate_2026/ui/page_setting/preference_setting_screen.dart';
import 'package:boilerplate_2026/ui/page_setting/security_setting_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/constant_asset.dart';
import '../../core/constant_values/constant_int_and_double.dart';
import '../../core/global_values/global_app_info.dart';
import '../../core/global_values/global_data.dart';
import '../../core/local_storages/sqflite/services/_setting_services/sqflite_log_app_services.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/state_management/providers/_settings/dev_mode_provider.dart';
import '../../core/state_management/providers/_settings/log_app_provider.dart';
import '../../core/state_management/providers/auth/user_provider.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/functions/page_routes_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../../core/utilities/theme_configs/themecolors.dart';
import '../../ui/_components/media/media_widgets.dart';
import '../_components/button/button_progress/animation_progress.dart';
import '../_components/custom_scaffold/custom_appbar.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_subwidget/popup_menu_item_widget.dart';
import '../_components/dialog/dialog_button/dialog_one_button.dart';
import '../_components/divider/custom_divider.dart';
import 'appearance_setting_screen.dart';
import 'developer_setting_screen.dart';
import 'log_app_setting_screen.dart';
import 'notification_setting_screen.dart';

class MainSettingScreen extends StatelessWidget {
  final bool? showBackButton;
  const MainSettingScreen({super.key, this.showBackButton});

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
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.main_header'), showBackButton: showBackButton ?? true,
        onPopupMenuSelected: (value) async {
          switch (value) {
            case '0': DevModeProvider.read(context).toggle(); break;
            case '1': showDialog(context: context, builder: (context) =>
              CustomDialogOneButton(
                header: context.tr('setting_pages.device_info_header'), description:
                  '${DevModeProvider.read(context).isActive ? 'ID: ${GlobalDeviceInfo.id}\n' : ''}'
                  'Merek: ${GlobalDeviceInfo.brand}\n'
                  'Model: ${GlobalDeviceInfo.model} ${GlobalDeviceInfo.board}\n'
                  'Manufaktur: ${GlobalDeviceInfo.manufacturer}\n'
                  'Versi OS: ${GlobalDeviceInfo.versionRelease} ${GlobalDeviceInfo.versionCodeName}\n'
                  'API: ${GlobalDeviceInfo.versionSdkInt.toString()}\n'
                  'Perangkat Fisik: ${GlobalDeviceInfo.getPysicalDevice()}\n'
                  'Versi Aplikasi: $localAppVersionText\n'
                  '${DevModeProvider.read(context).isActive ? 'Build Signature: $buildSignature\n' : ''}'
                  '${DevModeProvider.read(context).isActive ? 'Install Time: $installTime\n' : ''}',
                )
            ); break;
          }
        },
        popupMenuItemBuilder: (context){
          return [
            popupMenuItem(context, '0', DevModeProvider.read(context).isActive ? context.tr('setting_pages.disable_dev_mode') : context.tr('setting_pages.enable_dev_mode'),
                DevModeProvider.read(context).isActive ? Icons.toggle_on : Icons.toggle_off, ThemeColors.surface(context)),
            popupMenuItem(context, '1', context.tr('setting_pages.device_info'), Icons.devices_sharp, ThemeColors.blue(context)),
          ];
        }),
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      useSafeArea: true,
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.main_header'), showBackButton: showBackButton ?? true),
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
            decoration: BoxDecoration(color: ThemeColors.primaryLowFillTransparent(context), borderRadius: BorderRadius.circular(radiusTriangle)),
            child: Column(
              children: [
                _button(context: context, label: context.tr('setting_pages.account_setting'), image: loadImageAssetSVG(path: iconLogoSVG),
                    onTap: () => startScreenSwipe(context, ProfileScreen())),
                ColumnDivider(),
                _button(context: context, label: context.tr('setting_pages.appearance'), image: loadImageAssetSVG(path: iconLogoSVG),
                    onTap: () => startScreenSwipe(context, AppearanceSettingScreen())),
                ColumnDivider(),
                _button(context: context, label: context.tr('setting_pages.preference'), image: loadImageAssetSVG(path: iconLogoSVG),
                    onTap: () => startScreenSwipe(context, PreferenceSettingScreen())),
                ColumnDivider(),
                _button(context: context, label: '${context.tr('setting_pages.notification')}${provider.isActive ? " - 🔵DEV" : ''}', image: loadImageAssetSVG(path: iconLogoSVG),
                    onTap: () => startScreenSwipe(context, NotificationSettingScreen())),
                ColumnDivider(),
                _button(context: context, label: context.tr('setting_pages.permission'), image: loadImageAssetSVG(path: iconLogoSVG),
                    onTap: () => startScreenSwipe(context, PermissionSettingScreen())),
                ColumnDivider(),
                if (provider.isActive)...[
                  _button(context: context, label: '${context.tr('setting_pages.security')} - 🔵DEV', image: loadImageAssetSVG(path: iconLogoSVG),
                      onTap: () => startScreenSwipe(context, SecuritySettingScreen())),
                  ColumnDivider(),
                  Column(
                    children: [
                      _button(context: context, label: '${context.tr('setting_pages.app_log')} - 🔵DEV', image: loadImageAssetSVG(path: iconLogoSVG),
                        onTap: () async {
                          final value = await SqfliteLogAppServices.getLogTableSize();
                          if (!context.mounted) return;
                          LogAppSettingProvider.read(context).initialize();
                          startScreenSwipe(context, LogAppSettingScreen(dbSize: value.$1));
                        },
                      ),
                      ColumnDivider(),
                      _button(context: context, label: '${context.tr('setting_pages.dev_options')} - 🔵DEV', image: loadImageAssetSVG(path: iconLogoSVG),
                        onTap: () {
                          startScreenSwipe(context, DevSettingScreen());
                        }
                      ),
                      ColumnDivider(),
                    ],
                  )
                ],
                _button(context: context, label: context.tr('setting_pages.app_config'), image: loadImageAssetSVG(path: iconLogoSVG),
                    onTap: () async => await openAppSettings()),
                ColumnDivider(),
                _button(context: context, label: "Logout", image: loadImageAssetSVG(path: iconLogoSVG),
                    onTap: () => UserProvider.read(context)?.logout(context: context)),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _button({required BuildContext context, required String label, required Widget image, required VoidCallback onTap}){
    return AnimateProgressButton(
      labelButton: label,
      labelButtonStyle: TextStyles.medium(context).copyWith(color: ThemeColors.surface(context), fontWeight: FontWeight.bold),
      textAlign: TextAlign.start,
      containerColor: Colors.transparent,
      height: heightMid,
      prefixImage: image,
      useArrow: true,
      arrowColor: ThemeColors.primary(context),
      useShadow: false,
      onTap: onTap
    );
  }
}
