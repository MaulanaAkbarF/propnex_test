import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constant_values/constant_asset.dart';
import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../core/state_management/providers/auth/user_provider.dart';
import '../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../_components/button/button_progress/animation_progress.dart';
import '../../_components/custom_scaffold/custom_scaffold.dart';
import '../../_components/custom_text/custom_text.dart';
import '../../_components/divider/custom_divider.dart';
import '../../_components/media/media_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
      canPop: true,
      useSafeArea: true,
      useExtension: true,
      padding: EdgeInsets.zero,
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      canPop: true,
      useSafeArea: true,
      useExtension: true,
      padding: EdgeInsets.all(paddingPageMid),
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final user = userProvider.user;
        return ListView(
          children: [
            ColumnDivider(space: spaceFar),
            LoadCircleImage(imageUrl: user?.avatarUrl ?? "", fileImage: File(avatarDummy), radius: 50, usePhotoView: true),
            ColumnDivider(space: spaceMid),
            CText(
              text: user?.name?.trim().isNotEmpty == true ? user?.name ?? "PropNex" : context.tr('auth.profile_name_fallback'),
              align: TextAlign.center,
              maxLines: 1,
              style: TextStyles.large(context).copyWith(fontWeight: FontWeight.bold),
            ),
            ColumnDivider(),
            CText(
              text: user?.email ?? 'guest@mail.com',
              align: TextAlign.center,
              maxLines: 1,
              style: TextStyles.medium(context).copyWith(color: ThemeColors.greyHighContrast(context)),
            ),
            // IconButton(
            //   onPressed: () async => await userProvider.logout(context: context),
            //   icon: Icon(Icons.logout, color: ThemeColors.greyHighContrast(context)),
            //   hoverColor: ThemeColors.primary(context),
            // ),
            ColumnDivider(space: spaceFar),
            AnimateProgressButton(
              margin: EdgeInsets.symmetric(horizontal: paddingPageMid),
              labelButton: context.tr('auth.logout'),
              enableFirstCapitalize: false,
              onTap: () async => await userProvider.logout(context: context),
            ),
          ],
        );
      },
    );
  }
}
