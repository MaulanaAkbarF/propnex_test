import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/_setting_value/constant_setting.dart';
import '../../core/constant_values/constant_int_and_double.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/state_management/providers/_settings/security_provider.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../../core/utilities/theme_configs/themecolors.dart';
import '../_components/_other_custom_components/container/custom_container.dart';
import '../_components/custom_scaffold/custom_appbar.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_text/custom_text.dart';
import '../_components/divider/custom_divider.dart';

class SecuritySettingScreen extends StatelessWidget {
  const SecuritySettingScreen({super.key});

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
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.security_header'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      useSafeArea: true,
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.security_header'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    return Consumer<SecuritySettingProvider>(
      builder: (context, provider, child) {
      return ListView(
          shrinkWrap: true,
          children: [
            CText(text: context.tr('setting_pages.security_login_section'), style: TextStyles.large(context).copyWith(fontWeight: FontWeight.w300)),
            ColumnDivider(space: spaceVeryNear),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => provider.changeLoginSecurity(ListLoginSecurity.nothing.condition),
                    child: CustomContainerInfo(
                      backgroundColor: provider.loginSecurity == ListLoginSecurity.nothing ? ThemeColors.greyVeryLowContrast(context) : null,
                      shadowColor: ThemeColors.greyLowContrast(context).withValues(alpha: .7),
                      shadowBlurRadius: 20,
                      child: Column(
                        children: [
                          Icon(Icons.lock_open, size: iconBtnBig),
                          ColumnDivider(space: spaceVeryNear),
                          CText(text: context.tr('setting_pages.security_no_layer'), align: TextAlign.center, style: TextStyles.medium(context).copyWith(color: ThemeColors.greyHighContrast(context), fontWeight: FontWeight.bold))
                        ],
                      ),
                    ),
                  ),
                ),
                RowDivider(),
                Expanded(
                  child: GestureDetector(
                    onTap: () => provider.changeLoginSecurity(ListLoginSecurity.biometric.condition),
                    child: CustomContainerInfo(
                      backgroundColor: provider.loginSecurity == ListLoginSecurity.biometric ? ThemeColors.primaryLowFillTransparent(context) : null,
                      child: Column(
                        children: [
                          Icon(Icons.lock, size: iconBtnBig),
                          ColumnDivider(space: spaceVeryNear),
                          CText(text: context.tr('setting_pages.security_with_layer'), align: TextAlign.center, style: TextStyles.medium(context).copyWith(color: ThemeColors.primary(context), fontWeight: FontWeight.bold))
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          ],
        );
      },
    );
  }
}
