import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/_setting_value/constant_preferences.dart';
import '../../core/constant_values/constant_int_and_double.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/state_management/providers/_settings/preference_provider.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/functions/page_routes_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../../core/utilities/theme_configs/themecolors.dart';
import '../_components/button/button_settings/regular_button.dart';
import '../_components/custom_scaffold/custom_appbar.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_text/custom_text.dart';
import '../_components/divider/custom_divider.dart';
import 'language_setting_screen.dart';

class PreferenceSettingScreen extends StatelessWidget {
  const PreferenceSettingScreen({super.key});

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
        appBar: appBarWidget(context: context, title: context.tr('setting_pages.pref_header'), showBackButton: true),
        body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
        useSafeArea: true,
        appBar: appBarWidget(context: context, title: context.tr('setting_pages.pref_header'), showBackButton: true),
        body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    return ListView(
      shrinkWrap: true,
      children: [
        CText(text: context.tr('setting_pages.pref_language_section'), style: TextStyles.large(context).copyWith(fontWeight: FontWeight.w300)),
        ColumnDivider(space: spaceVeryNear),
        GestureDetector(
          onTap: () => startScreenSwipe(context, LanguageSettingScreen()),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radiusTriangle),
              border: Border.all(color: ThemeColors.primary(context).withValues(alpha: .5))
            ),
            child: Column(
              children: [
                CText(text: PreferenceSettingProvider.read(context).language.flagEmoji, maxLines: 1, style: TextStyles.colossal(context)),
                CText(text: PreferenceSettingProvider.read(context).language.text(context), maxLines: 1, style: TextStyles.large(context).copyWith(
                  color: ThemeColors.typographyVeryHighContrast(context),
                  fontWeight: FontWeight.bold
                )),
                ColumnDivider(space: spaceVeryNear),
                CText(text: context.tr('setting_pages.pref_change_language'), maxLines: 1, style: TextStyles.small(context).copyWith(
                  color: ThemeColors.danger(context),
                  fontWeight: FontWeight.w600
                )),
                ColumnDivider(),
              ],
            ),
          ),
        ),
        
        ColumnDivider(space: spaceFar),
        CText(text: context.tr('setting_pages.pref_time_date_section'), style: TextStyles.large(context).copyWith(fontWeight: FontWeight.w300)),
        ColumnDivider(space: spaceVeryNear),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.pref_timezone'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          value: PreferenceSettingProvider.watch(context).timeZone.text(context),
          items: ListTimeZone.values.map((e) => e.text(context)).toList(),
          onChanged: (String? newValue) => newValue != null ? PreferenceSettingProvider.read(context).setTimeZone(newValue, true) : {},
        ),
        ColumnDivider(),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.pref_date_format'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          value: PreferenceSettingProvider.watch(context).dateFormat.text(context),
          items: ListDateFormat.values.map((e) => e.text(context)).toList(),
          onChanged: (String? newValue) => newValue != null ? PreferenceSettingProvider.read(context).setDateFormat(newValue) : {},
        ),
        ColumnDivider(),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.pref_time_format'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          value: PreferenceSettingProvider.watch(context).timeFormat.text(context),
          items: ListTimeFormat.values.map((e) => e.text(context)).toList(),
          onChanged: (String? newValue) => newValue != null ? PreferenceSettingProvider.read(context).setTimeFormat(newValue) : {},
        ),
        ColumnDivider(space: spaceFar),
        CText(text: context.tr('setting_pages.pref_animation_section'), style: TextStyles.large(context).copyWith(fontWeight: FontWeight.w300)),
        ColumnDivider(space: spaceVeryNear),
        SettingMenuDropdown(
          labelButton: context.tr('setting_pages.pref_enable_animation'),
          containerColor: ThemeColors.primary(context),
          containerOpacity: .1,
          useSwitch: true,
          valueSwitch: PreferenceSettingProvider.watch(context).useAnimation.condition,
          onChangedSwitch: (bool? newValue) => newValue != null ? PreferenceSettingProvider.read(context).setUseAnimation(newValue) : {},
        ),
        ColumnDivider(),
        Opacity(
          opacity: PreferenceSettingProvider.read(context).useAnimation.condition ? 1.0 : .3,
          child: SettingMenuDropdown(
            labelButton: context.tr('setting_pages.pref_custom_page_transition'),
            containerColor: ThemeColors.primary(context),
            containerOpacity: .1,
            useSwitch: true,
            valueSwitch: PreferenceSettingProvider.watch(context).pageTransition.condition,
            onChangedSwitch: (bool? newValue) => PreferenceSettingProvider.read(context).useAnimation.condition
              ? newValue != null ? PreferenceSettingProvider.read(context).setPageTransition(newValue) : {} : null,
          ),
        ),
        ColumnDivider(),
        Opacity(
          opacity: PreferenceSettingProvider.read(context).useAnimation.condition ? 1.0 : .3,
          child: SettingMenuDropdown(
            labelButton: context.tr('setting_pages.pref_page_animation'),
            containerColor: ThemeColors.primary(context),
            containerOpacity: .1,
            useSwitch: true,
            valueSwitch: PreferenceSettingProvider.watch(context).pageAnimation.condition,
            onChangedSwitch: (bool? newValue) => PreferenceSettingProvider.read(context).useAnimation.condition
                ? newValue != null ? PreferenceSettingProvider.read(context).setPageAnimation(newValue) : {} : null,
          ),
        ),
        ColumnDivider(),
      ],
    );
  }
}
