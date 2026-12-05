import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/constant_int_and_double.dart';
import '../../core/local_storages/shared_preferences/user/shared_user.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/state_management/providers/auth/user_provider.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/functions/system_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../../core/utilities/theme_configs/themecolors.dart';
import '../_components/button/button_progress/animation_progress.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_text/custom_text.dart';
import '../_components/divider/custom_divider.dart';
import '../_components/modal_bottom_sheet/regular_bottom_sheet.dart';

class LoginScreen extends StatefulWidget {
  final bool showSavedAccount;

  const LoginScreen({super.key, required this.showSavedAccount});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) await SharedPrefUsers.saveInitialUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _showCloseAppModal(context);
      },
      child: Consumer<AppearanceSettingProvider>(
        builder: (context, provider, child) {
          final isTablet = provider.isTabletMode.condition && getMediaQueryWidth(context) > provider.tabletModePixel.value;
          return CustomScaffold(
            canPop: false,
            useSafeArea: !Platform.isIOS,
            useOnlyTopSafeArea: true,
            useExtension: true,
            avoidBottomInset: false,
            padding: EdgeInsets.zero,
            body: _body(context, isTablet),
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, bool isTablet) {
    final horizontalPadding = isTablet ? paddingPageVeryFar * 2 : paddingPageFar;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CText(
                text: context.tr('auth.login_title'),
                align: TextAlign.center,
                style: TextStyles.giant(context)
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              ColumnDivider(space: spaceNear),
              CText(
                text: context.tr('auth.login_description'),
                align: TextAlign.center,
                style: TextStyles.medium(context)
                    .copyWith(color: ThemeColors.greyHighContrast(context)),
              ),
              ColumnDivider(space: spaceFar),
              AnimateProgressButton(
                labelButton: context.tr('auth.google'),
                labelButtonStyle: TextStyles.medium(context).copyWith(
                  color: ThemeColors.surface(context),
                  fontWeight: FontWeight.bold,
                ),
                prefixImage: Icon(
                  Icons.g_mobiledata,
                  size: iconBtnBig,
                  color: ThemeColors.surface(context),
                ),
                containerColor: ThemeColors.greyVeryLowContrast(context),
                height: heightTowering,
                useShadow: false,
                enableFirstCapitalize: false,
                onTap: () async =>
                    await UserProvider.read(context)?.signInWithGoogle(context),
              ),
              if (Platform.isIOS) ...[
                ColumnDivider(space: spaceNear),
                AnimateProgressButton(
                  labelButton: context.tr('auth.apple'),
                  labelButtonStyle: TextStyles.medium(context).copyWith(
                    color: ThemeColors.surface(context),
                    fontWeight: FontWeight.bold,
                  ),
                  prefixImage: Icon(
                    Icons.apple,
                    size: iconBtnSemiBig,
                    color: ThemeColors.surface(context),
                  ),
                  containerColor: ThemeColors.greyVeryLowContrast(context),
                  height: heightTowering,
                  useShadow: false,
                  enableFirstCapitalize: false,
                  onTap: () async =>
                      await UserProvider.read(context)
                          ?.signInWithApple(context),
                ),
              ],
              ColumnDivider(space: spaceNear),
              AnimateProgressButton(
                labelButton: context.tr('auth.guest'),
                labelButtonStyle: TextStyles.medium(context).copyWith(
                  color: ThemeColors.surface(context),
                  fontWeight: FontWeight.bold,
                ),
                prefixImage: Icon(
                  Icons.person_outline,
                  size: iconBtnSemiBig,
                  color: ThemeColors.surface(context),
                ),
                containerColor: ThemeColors.greyVeryLowContrast(context),
                height: heightTowering,
                useShadow: false,
                enableFirstCapitalize: false,
                onTap: () async =>
                    await UserProvider.read(context)
                        ?.signInWithGuestMode(context),
              ),
              ColumnDivider(space: spaceMid),
              CText(
                text: context.tr('auth.guest_description'),
                align: TextAlign.center,
                style: TextStyles.small(context)
                    .copyWith(color: ThemeColors.greyHighContrast(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCloseAppModal(BuildContext context) {
    showRegularBottomSheet(
      context: context,
      title: context.tr('bottomsheet_quitapp.title'),
      description: context.tr('bottomsheet_quitapp.description'),
      labelButton: context.tr('bottomsheet_quitapp.button_accepted'),
      buttonColor: ThemeColors.danger(context),
      labelDeclineButton: context.tr('bottomsheet_quitapp.button_declined'),
      onTap: () async => quitApp(),
    );
  }
}
