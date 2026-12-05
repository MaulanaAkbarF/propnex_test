import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/_setting_value/constant_appearance.dart';
import '../../core/constant_values/constant_int_and_double.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../../core/utilities/theme_configs/themecolors.dart';
import '../_components/button/button_settings/regular_button.dart';
import '../_components/custom_scaffold/custom_appbar.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_text/custom_text.dart';
import '../_components/divider/custom_divider.dart';

class AppearanceSettingScreen extends StatelessWidget {
  const AppearanceSettingScreen({super.key});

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
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.appearance'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      useSafeArea: true,
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.appearance'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    return ListView(
      shrinkWrap: true,
      children: [
        CText(text: context.tr('setting_pages.appearance_font_section'), style: TextStyles.large(context).copyWith(fontWeight: FontWeight.w300)),
        ColumnDivider(space: spaceVeryNear),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.appearance_font_type'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          value: AppearanceSettingProvider.watch(context).fontType,
          items: ListFontType.values.map((e) => e.label).toList(),
          onChanged: (String? newValue) => newValue != null ? AppearanceSettingProvider.read(context).setFontType(newValue, notify: true) : {},
        ),
        ColumnDivider(),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.appearance_font_size'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          value: AppearanceSettingProvider.watch(context).fontSizeString.text(context),
          items: ListFontSize.values.map((e) => e.text(context)).toList(),
          onChanged: (String? newValue) => newValue != null ? AppearanceSettingProvider.read(context).setFontSize(
            ListFontSize.values.firstWhere((e) => e.text(context) == newValue, orElse: () => ListFontSize.medium).label,
            notify: true
          ) : {},
        ),
        ColumnDivider(space: spaceFar),
        CText(text: context.tr('setting_pages.appearance_theme_section'), style: TextStyles.large(context).copyWith(fontWeight: FontWeight.w300)),
        ColumnDivider(space: spaceVeryNear),
        // _themeButton(context: context, label: ListThemeApp.light.text(context), desc: ListThemeApp.light.desc(context),
        //     imagePath: imgLightMode, onTap: () => AppearanceSettingProvider.read(context).setThemeType(context, ListThemeApp.light.label, notify: true)),
        // _themeButton(context: context, label: ListThemeApp.dark.text(context), desc: ListThemeApp.dark.desc(context),
        //     imagePath: imgDarkMode, onTap: () => AppearanceSettingProvider.read(context).setThemeType(context, ListThemeApp.dark.label, notify: true)),
        // _themeButton(context: context, label: ListThemeApp.system.text(context), desc: ListThemeApp.system.desc(context),
        //     imagePath: imgDarkMode, onTap: () => AppearanceSettingProvider.read(context).setThemeType(context, ListThemeApp.system.label, notify: true)),
        // _themeButton(context: context, label: ListThemeApp.black.text(context), desc: ListThemeApp.black.desc(context),
        //     imagePath: imgBlackMode, onTap: () => AppearanceSettingProvider.read(context).setThemeType(context, ListThemeApp.black.label, notify: true)),
        _themeButton(context: context, themeItem: ListThemeApp.light,
            icon: Icons.light_mode, onTap: () => AppearanceSettingProvider.read(context).setThemeType(context, ListThemeApp.light.label, notify: true)),
        _themeButton(context: context, themeItem: ListThemeApp.dark,
            icon: Icons.dark_mode, onTap: () => AppearanceSettingProvider.read(context).setThemeType(context, ListThemeApp.dark.label, notify: true)),
        _themeButton(context: context, themeItem: ListThemeApp.system,
            icon: Icons.brightness_auto_outlined, onTap: () => AppearanceSettingProvider.read(context).setThemeType(context, ListThemeApp.system.label, notify: true)),
        _themeButton(context: context, themeItem: ListThemeApp.black,
            icon: Icons.brightness_auto, onTap: () => AppearanceSettingProvider.read(context).setThemeType(context, ListThemeApp.black.label, notify: true)),
        ColumnDivider(space: spaceFar),
        CText(text: context.tr('setting_pages.appearance_pref_section'), style: TextStyles.large(context).copyWith(fontWeight: FontWeight.w300)),
        ColumnDivider(space: spaceVeryNear),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.appearance_use_material3'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          useSwitch: true,
          valueSwitch: AppearanceSettingProvider.watch(context).preferredUseMaterial3.condition,
          onChangedSwitch: (bool? newValue) => newValue != null ? AppearanceSettingProvider.read(context).setPreferredUseMaterial3(newValue, notify: true) : {},
        ),
        ColumnDivider(),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.appearance_vertical_orientation'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          useSwitch: true,
          valueSwitch: AppearanceSettingProvider.watch(context).preferredOrientation.condition,
          onChangedSwitch: (bool? newValue) => newValue != null ? AppearanceSettingProvider.read(context).setPreferredOrientation(newValue, notify: true) : {},
        ),
        ColumnDivider(),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.appearance_enable_notch'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          useSwitch: true,
          valueSwitch: AppearanceSettingProvider.watch(context).isSafeArea.condition,
          onChangedSwitch: (bool? newValue) => newValue != null ? AppearanceSettingProvider.read(context).setIsSafeArea(newValue, notify: true) : {},
        ),
        ColumnDivider(),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.appearance_enable_tablet_mode'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          useSwitch: true,
          valueSwitch: AppearanceSettingProvider.watch(context).isTabletMode.condition,
          onChangedSwitch: (bool? newValue) => newValue != null ? AppearanceSettingProvider.read(context).setIsTabletMode(newValue, notify: true) : {},
        ),
        ColumnDivider(),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.appearance_change_to_tablet_mode'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          value: AppearanceSettingProvider.watch(context).tabletModePixel.text(context),
          items: ListChangeToTabletMode.values.map((e) => e.text(context)).toList(),
          onChanged: (String? newValue) => newValue != null ? AppearanceSettingProvider.read(context).setTabletModePixel(
            ListChangeToTabletMode.values.firstWhere((e) => e.text(context) == newValue, orElse: () => ListChangeToTabletMode.normal).label,
            notify: true
          ) : {},
        ),
        ColumnDivider(),
      ],
    );
  }

  // Widget _themeButton({required BuildContext context, required String label, required String desc, required String imagePath, required VoidCallback onTap}){
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: paddingNear),
  //     child: GestureDetector(
  //       onTap: () => onTap(),
  //       child: SizedBox(
  //         height: AppearanceSettingProvider.read(context).fontSizeString.value * 8,
  //         child: Stack(
  //           children: [
  //             ClipRRect(borderRadius: BorderRadius.circular(radiusSquare),
  //               child: Opacity(opacity: .9, child: loadImageAssetPNG(path: imagePath, width: getMediaQueryWidth(context),
  //                 height: AppearanceSettingProvider.read(context).fontSizeString.value * 8))),
  //             Padding(
  //               padding: const EdgeInsets.all(paddingMid),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Row(
  //                     children: [
  //                       CText(text: label, maxLines: 1, style: TextStyles.semiGiant(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
  //                       RowDivider(),
  //                       if (AppearanceSettingProvider.read(context).themeType.text == label) Icon(Icons.star, size: iconBtnSmall, color: ThemeColors.yellow(context))
  //                     ],
  //                   ),
  //                   CText(text: desc, maxLines: 2, style: TextStyles.medium(context).copyWith(color: Colors.white)),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _themeButton({required BuildContext context, required ListThemeApp themeItem, required IconData icon, required VoidCallback onTap}){
    return Padding(
      padding: const EdgeInsets.only(bottom: paddingNear),
      child: GestureDetector(
        onTap: () => onTap(),
        child: Container(
          padding: EdgeInsets.all(paddingMid),
          decoration: BoxDecoration(
            color: ThemeColors.primaryLowFillTransparent(context),
            borderRadius: BorderRadius.circular(radiusTriangle),
            // border: Border.all(color: ThemeColors.primary(context).withValues(alpha: .5))
          ),
          child: Row(
            children: [
              Icon(icon, size: iconBtnMid),
              RowDivider(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CText(text: themeItem.text(context), maxLines: 1, style: TextStyles.large(context).copyWith(
                          color: ThemeColors.typographyVeryHighContrast(context),
                          fontWeight: FontWeight.bold,
                          fontFamily: ListFontType.urbanist.label
                        )),
                        RowDivider(space: spaceVeryNear),
                        if (AppearanceSettingProvider.read(context).themeType == themeItem) Icon(Icons.star, size: iconBtnVerySmall, color: ThemeColors.warning(context))
                      ],
                    ),
                    CText(text: themeItem.desc(context), maxLines: 3, style: TextStyles.medium(context)),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
