import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/_setting_value/constant_notification.dart';
import '../../core/constant_values/constant_int_and_double.dart';
import '../../core/global_values/global_data.dart';
import '../../core/services/firebase/firebase_messaging.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/state_management/providers/_settings/dev_mode_provider.dart';
import '../../core/state_management/providers/_settings/notification_provider.dart';
import '../../core/utilities/functions/logger_func.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/functions/system_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../../core/utilities/theme_configs/themecolors.dart';
import '../_components/button/button_settings/regular_button.dart';
import '../_components/custom_scaffold/custom_appbar.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_text/custom_text.dart';
import '../_components/divider/custom_divider.dart';

class NotificationSettingScreen extends StatelessWidget {
  const NotificationSettingScreen({super.key});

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
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.notification_header'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      useSafeArea: true,
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.notification_header'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    return StatefulBuilder(
      builder: (context, setState) {
        return ListView(
          shrinkWrap: true,
          children: [
            SettingMenuDropdown(
              labelButton: context.tr('setting_pages.notification_sound'),
              containerColor: ThemeColors.primary(context),
              containerOpacity: .1,
              useSwitch: true,
              valueSwitch: NotificationSettingProvider.watch(context).notificationSound.condition,
              onChangedSwitch: (bool? newValue) => newValue != null ? NotificationSettingProvider.read(context).toggleNotificationSound(context, newValue) : null,
            ),
            ColumnDivider(),
            SettingMenuDropdown(
              labelButton: context.tr('setting_pages.notification_sound_type'),
              containerColor: ThemeColors.primary(context),
              containerOpacity: .1,
              value: NotificationSettingProvider.watch(context).notificationSoundType.text(context),
              items: ListNotificationSoundType.values.map((e) => e.text(context)).toList(),
              onChanged: (String? newValue) => newValue != null ? NotificationSettingProvider.read(context).setNotificationSoundType(
                  context,
                  ListNotificationSoundType.values.firstWhere((e) => e.text(context) == newValue, orElse: () => ListNotificationSoundType.system).label
              ) : null,
            ),
            ColumnDivider(),
            SettingMenuDropdown(
              labelButton: context.tr('setting_pages.notification_vibration'),
              containerColor: ThemeColors.primary(context),
              containerOpacity: .1,
              useSwitch: true,
              valueSwitch: NotificationSettingProvider.watch(context).notificationVibration.condition,
              onChangedSwitch: (bool? newValue) => newValue != null ? NotificationSettingProvider.read(context).toggleNotificationVibration(context, newValue) : null,
            ),
            ColumnDivider(),
            if (DevModeProvider.read(context).isActive)...[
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
                        CText(text: 'FCM Token', style: TextStyles.medium(context).copyWith(fontWeight: FontWeight.w600)),
                        ColumnDivider(),
                        CText(text: GlobalData.fcmToken ?? context.tr('setting_pages.dev_no_token'), align: TextAlign.left, style: TextStyles.small(context).copyWith(
                          color: ThemeColors.typographyVeryHighContrast(context),
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace'
                        )),
                        ColumnDivider(),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.refresh, size: iconBtnMid),
                              style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.successVeryLowContrast(context))),
                              onPressed: () async {
                                await fcmNotificationInit(context).then((_) async => await FirebaseMessaging.instance.getToken().then((value) => setState(() => GlobalData.fcmToken = value ?? '')));
                              }),
                            RowDivider(),
                            IconButton(
                              icon: Icon(Icons.copy_rounded, size: iconBtnMid),
                              style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.infoLowFillTransparent(context))),
                              onPressed: () => GlobalData.fcmToken != null
                                  ? copyText(context, GlobalData.fcmToken ?? context.tr('setting_pages.dev_no_token'), response: context.tr('setting_pages.notification_fcm_token_copied', namedArgs: {'token': GlobalData.fcmToken ?? ''})) : clog(context.tr('setting_pages.notification_fcm_token_empty'))
                            ),
                            RowDivider(),
                            IconButton(
                              icon: Icon(Icons.share, size: iconBtnMid),
                              style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.primaryLowFillTransparent(context))),
                              onPressed: () => shareContent(context, GlobalData.fcmToken ?? context.tr('setting_pages.dev_no_token'))
                            ),
                            RowDivider(),
                            IconButton(
                              icon: Icon(Icons.notifications_active, size: iconBtnMid),
                              style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(ThemeColors.infoLowFillTransparent(context))),
                              onPressed: () => triggerLocalNotification()
                            ),
                          ],
                        )
                      ],
                    );
                  }
                ),
              )
            ]
          ],
        );
      }
    );
  }
}
