import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/_setting_value/constant_preferences.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/state_management/providers/_settings/preference_provider.dart';
import '../../core/utilities/functions/localization_func.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../_components/custom_scaffold/custom_appbar.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/selected_item/list_radio_button.dart';

class LanguageSettingScreen extends StatelessWidget {
  const LanguageSettingScreen({super.key});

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
      appBar: appBarWidget(context: context, title: context.tr('page_profile_main.button_2'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      useSafeArea: true,
      appBar: appBarWidget(context: context, title: context.tr('page_profile_main.button_2'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    return ListView(
      shrinkWrap: true,
      children: [
        // SettingMenuDropdown(
        //   labelButton: 'Bahasa Sistem',
        //   containerColor: ThemeColors.primary(context),
        //   containerOpacity: .1,
        //   value: PreferenceSettingProvider.watch(context).language.label,
        //   items: ListLanguage.values.map((e) => e.text(context)).toList(),
        //   onChanged: (String? newValue) => newValue != null ? PreferenceSettingProvider.read(context).setLanguage(context, newValue) : {},
        // ),
        CustomRadioButtonGroup(
          selectedIndex: getLanguageIndex(PreferenceSettingProvider.read(context).language.label),
          listRadioItem: ListLanguage.values.map((e) => RadioItem(text: "${e.flagEmoji} ‎ ‎ ‎ ${e.text(context)}")).toList(),
          axis: Axis.vertical,
          style: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold),
          reverse: true,
          onSelected: (value) => getLanguageIndex(value.text, context: context)
        )
      ],
    );
  }
}
