import 'package:boilerplate_2026/ui/page_setting/_main_setting_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../ui/_components/media/media_widgets.dart';
import '../../ui/page_main/dashboard/dashboard_screen.dart';
import '../../ui/page_main/profile/profile_screen.dart';
import '../constant_values/constant_asset.dart';
import '../constant_values/constant_int_and_double.dart';
import '../models/_utilities_models/model_bottom_navbar.dart';
import '../utilities/theme_configs/themecolors.dart';

/// Data dari Bottom Navigation Bar utama (saat pengguna berhasil verifikasi [SebelumLogin] dan setelah splash screen [SetelahLogin]
class GlobalMainNavbarList {
  final BuildContext context;

  GlobalMainNavbarList(this.context);

  List<BottomNavbarModel> get listBottomNavbar => [
    BottomNavbarModel(page: DashboardScreen(), title: context.tr('navbar_main.1'), iconImage: null),
    BottomNavbarModel(page: ProfileScreen(), title: context.tr('navbar_main.2'), iconImage: null),
    BottomNavbarModel(page: MainSettingScreen(showBackButton: false), title: context.tr('navbar_main.3'), iconImage: null),
  ];

  Widget getIconForIndex(int index, bool isSelected) {
    final iconPaths = [iconDashboard, iconDashboard, iconDashboard, iconDashboard];
    if (index >= iconPaths.length) return Container();
    return loadImageAssetSVG(
      path: iconPaths[index],
      width: iconBtnSmall * 1.3,
      height: iconBtnSmall * 1.3,
      colorFilter: ColorFilter.mode(isSelected ? ThemeColors.secondaryRevert(context) : ThemeColors.secondary(context), BlendMode.srcIn)
    );
  }
}