import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constant_values/_setting_value/constant_log_app.dart';
import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/global_values/global_data.dart';
import '../../../core/global_values/global_main_navbar.dart';
import '../../../core/models/_utilities_models/model_bottom_navbar.dart';
import '../../../core/services/app_lifecycle/app_lifecycle_global_services.dart';
import '../../../core/services/firebase/firebase_messaging.dart';
import '../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../core/state_management/providers/_settings/permission_provider.dart';
import '../../../core/state_management/providers/auth/user_provider.dart';
import '../../../core/state_management/providers/_utilities/location_provider.dart';
import '../../../core/state_management/providers/_utilities/main_navbar_provider.dart';
import '../../../core/utilities/functions/add_logs_func.dart';
import '../../../core/utilities/functions/logger_func.dart';
import '../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/functions/system_func.dart';
import '../../../core/utilities/theme_configs/textstyles.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../_components/button/button_progress/animation_progress.dart';
import '../../_components/custom_scaffold/custom_scaffold.dart';
import '../../_components/custom_text/custom_text.dart';
import '../../_components/divider/custom_divider.dart';
import '../../_components/media/media_widgets.dart';
import '../../_components/modal_bottom_sheet/regular_bottom_sheet.dart';

class MainNavbarScreen extends StatefulWidget {
  const MainNavbarScreen({super.key});

  @override
  State<MainNavbarScreen> createState() => _MainNavbarScreenState();
}

class _MainNavbarScreenState extends State<MainNavbarScreen> {

  @override
  void initState() {
    AppLifecycleServices(context).initialize();

    /// Taruh di initState biar ga dipanggil berulang-ulang
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        /// Panggil FCM init hanya sekali untuk mengatasi duplikasi FCM listener
        if (GlobalData.isFcmHasInitialized == false){
          /// Letakkan kode ini pada halaman awal yang tampil ketika pertama kali membuka aplikasi
          /// Namun jangan letakkan kode ini pada halaman splash screen atau sejenisnya
          /// Letakkan pada halaman login [jika tidak ada fitur auto-login] atau halaman beranda [jika terdapat fitur auto-login]
          /// Karena kode ini juga mencakup penanganan aksi notifikasi pada saat aplikasi dimatikan [onTerminated]
          await startInitFcm(context);
        }
        if (!mounted) return;
        registerBackgroundMessage(context);
      } catch (e, s) {
        clog('Terjadi kesalahan saat init FCM di MainNavbar: $e\n$s');
        addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      }
      await PermissionSettingProvider.read(context).requestLocationPermission(context: context, setRequest: true, fromFirstRequest: true);
      if (!mounted) return;
      await LocationProvider.read(context)?.getCurrentUserLocation(context, dialogContext: Platform.isIOS ? null : context, setRequest: true, fromFirstRequest: true, timeout: 30);
      if (!mounted) return;
      await Future.wait([
        /// Jalankan fungsi untuk mengambil data awal pengguna sebelum masuk ke dashboard (opsional)
      ], eagerError: false);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        showCloseAppModal(context);
      },
      child: Consumer2<AppearanceSettingProvider, MainNavbarProvider>(
        builder: (context, provider, provider2, child) {
          if (provider.isTabletMode.condition){
            if (getMediaQueryWidth(context) > provider.tabletModePixel.value) return _setTabletLayout(context, provider2);
            if (getMediaQueryWidth(context) < provider.tabletModePixel.value) return _setPhoneLayout(context, provider2);
          }
          return _setPhoneLayout(context, provider2);
        }
      ),
    );
  }

  Widget _setPhoneLayout(BuildContext context, MainNavbarProvider provider){
    return CustomScaffold(
      canPop: false,
      padding: EdgeInsets.zero,
      backgroundColor: ThemeColors.secondaryLowContrastRevert(context),
      body: _bodyWidget(context, provider),
      bottomNavigation: _customBottomNavigation(context, provider)
    );
  }

  Widget _setTabletLayout(BuildContext context, MainNavbarProvider provider){
    return CustomScaffold(
      canPop: false,
      padding: EdgeInsets.zero,
      backgroundColor: ThemeColors.secondaryLowContrastRevert(context),
      body: _bodyWidget(context, provider),
      bottomNavigation: _customBottomNavigation(context, provider)
    );
  }

  Widget _bodyWidget(BuildContext context, MainNavbarProvider provider) {
    final navbarData = GlobalMainNavbarList(context);
    return Column(
      children: [
        // Consumer<UserProvider>(
        //   builder: (context, userProvider, child) => _profileInfo(context, userProvider),
        // ),
        Expanded(
          child: PageView(
            controller: provider.pageController,
            physics: const BouncingScrollPhysics(),
            // /// Pas index 2, matikan physics pageview utama biar TabBarView nya bisa diswipe
            // physics: provider.selectedIndex == 1 || provider.selectedIndex == 2 ? const NeverScrollableScrollPhysics() : const BouncingScrollPhysics(),
            onPageChanged: (index) => provider.onPageChanged(context, index),
            children: navbarData.listBottomNavbar.map((data) => data.page).toList(),
          ),
        ),
      ],
    );
  }

  Widget _profileInfo(BuildContext context, UserProvider userProvider) {
    final user = userProvider.user;
    if (userProvider.isGuestMode || user == null) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.all(paddingMid),
      padding: EdgeInsets.all(paddingMid),
      decoration: BoxDecoration(
        color: ThemeColors.onSurface(context),
        borderRadius: BorderRadius.circular(radiusTriangle),
        boxShadow: [
          BoxShadow(
            color: ThemeColors.primary(context).withValues(alpha: .1),
            blurRadius: shadowBlurLow,
            spreadRadius: shadowSpreadLow,
          ),
        ],
      ),
      child: Row(
        children: [
          LoadCircleImage(imageUrl: user.avatarUrl, radius: iconBtnVeryBig),
          RowDivider(space: spaceNear),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CText(
                  text: user.name?.trim().isNotEmpty == true ? user.name! : context.tr('auth.profile_name_fallback'),
                  maxLines: 1,
                  style: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold),
                ),
                CText(
                  text: user.email ?? '-',
                  maxLines: 1,
                  style: TextStyles.small(context).copyWith(color: ThemeColors.greyHighContrast(context)),
                ),
              ],
            ),
          ),
          AnimateProgressButton(
            labelButton: context.tr('auth.logout'),
            labelButtonStyle: TextStyles.small(context).copyWith(
              color: ThemeColors.surface(context),
              fontWeight: FontWeight.bold,
            ),
            prefixImage: Icon(Icons.logout, size: iconBtnSmall, color: ThemeColors.surface(context)),
            containerColor: ThemeColors.danger(context),
            height: heightTall,
            useShadow: false,
            enableFirstCapitalize: false,
            onTap: () async => await userProvider.logout(context: context),
          ),
        ],
      ),
    );
  }

  Widget _customBottomNavigation(BuildContext context, MainNavbarProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeColors.onSurface(context),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(radiusTriangle), topRight: Radius.circular(radiusTriangle)),
        boxShadow: [
          BoxShadow(
            color: ThemeColors.primary(context).withValues(alpha: .15),
            offset: const Offset(0, -4),
            blurRadius: shadowBlurHigh * 2,
            spreadRadius: shadowSpreadHigh
          )
        ]
      ),
      child: SafeArea(
        top: true,
        bottom: Platform.isIOS ? false : true,
        minimum: Platform.isIOS ? EdgeInsets.only(bottom: paddingMid) : EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: paddingNear),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: GlobalMainNavbarList(context).listBottomNavbar.asMap().entries.map((entry) {
              int index = entry.key;
              BottomNavbarModel data = entry.value;
              bool isSelected = provider.selectedIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => provider.changePageIndex(context, index),
                  child: _buildCustomNavItem(context, data, isSelected, index),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomNavItem(BuildContext context, BottomNavbarModel data, bool isSelected, int index) {
    final iconWidget = GlobalMainNavbarList(context).getIconForIndex(index, isSelected);

    if (isSelected) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: paddingNear * 0.5, horizontal: paddingNear * 1.2),
        child: Container(
          constraints: BoxConstraints(minWidth: double.infinity),
          padding: EdgeInsets.symmetric(horizontal: paddingNear, vertical: paddingNear * 0.5),
          decoration: BoxDecoration(color: ThemeColors.primary(context), borderRadius: BorderRadius.circular(radiusSquare)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: iconBtnSmall * 1.3, child: iconWidget),
              ColumnDivider(space: 3),
              CText(text: data.title, maxLines: 1, style: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold, color: Colors.white))
            ],
          ),
        ),
      );
    } else {
      return Container(
        constraints: BoxConstraints(minWidth: double.infinity),
        decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(radiusSquare)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: iconBtnSmall * 1.3, child: iconWidget),
            ColumnDivider(space: 3),
            CText(text: data.title, maxLines: 1, style: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.surface(context)))
          ],
        ),
      );
    }
  }

  void showCloseAppModal(BuildContext context){
    showRegularBottomSheet(
      context: context,
      title: context.tr('bottomsheet_quitapp.title'),
      description: context.tr('bottomsheet_quitapp.description'),
      labelButton: context.tr('bottomsheet_quitapp.button_accepted'),
      buttonColor: ThemeColors.danger(context),
      labelDeclineButton: context.tr('bottomsheet_quitapp.button_declined'),
      onTap: () async => quitApp()
    );
  }
}
