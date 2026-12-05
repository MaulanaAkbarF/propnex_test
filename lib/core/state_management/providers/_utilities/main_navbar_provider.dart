import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../constant_values/constant_enum.dart';
import '../../../constant_values/constant_int_and_double.dart';
import '../../../utilities/functions/convert_func/convert_system_value_func.dart';

class MainNavbarProvider extends ChangeNotifier{
  late PageController _pageController = PageController(initialPage: _selectedIndex);
  SystemUiOverlayStyle _systemUiOverlayStyle = SystemUiOverlayStyle();
  int _selectedIndex = 0;
  int _selectedHistoryIndex = 0;
  int _selectedPromoIndex = 0;
  final double _iconSize = iconBtnSmall * 1.3;

  PageController get pageController => _pageController;
  SystemUiOverlayStyle get systemUiOverlayStyle => _systemUiOverlayStyle;
  int get selectedIndex => _selectedIndex;
  int get selectedHistoryIndex => _selectedHistoryIndex;
  int get selectedPromoIndex => _selectedPromoIndex;
  double get iconSize => _iconSize;

  /// Dipanggil sebelum startScreenRemoveAll agar PageView baru langsung
  /// mount pada halaman yang benar tanpa perlu jumpToPage setelah attach.
  void rebuildPageController() {
    _pageController.dispose();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  void changePageIndex(BuildContext context, int index){
    setSelectedIndex(context, index);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(index);
    }
    notifyListeners();
  }

  void setHistoryIndex(int index) => _selectedHistoryIndex = index;

  void setPromoIndex(int index) => _selectedPromoIndex = index;

  void animatePageIndex(BuildContext context, int index) {
    setSelectedIndex(context, index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCirc,
      );
    }
    notifyListeners();
  }

  void onPageChanged(BuildContext context, int index) {
    setSelectedIndex(context, index);
    notifyListeners();
  }

  void setSelectedIndex(BuildContext context, int index){
    _selectedIndex = index;
    _systemUiOverlayStyle = getSystemUIOverlay(context);
  }

  SystemUiOverlayStyle getSystemUIOverlay(BuildContext context){
    if (_selectedIndex == 0) {
      return setSystemUIOverlayStyle(
        context,
        SystemUIOverlayStyle.TRANSPARENT,
        iconBrightness: Brightness.light,
        type: Platform.isIOS ? SystemUIOverlayType.TOP : SystemUIOverlayType.SHOWALL,
        showNavigation: Platform.isIOS ? false : true
      );
    }
    return setSystemUIOverlayStyle(
      context,
      SystemUIOverlayStyle.TRANSPARENT,
      iconBrightness: Brightness.dark,
      type: Platform.isIOS ? SystemUIOverlayType.TOP : SystemUIOverlayType.SHOWALL,
      showNavigation: Platform.isIOS ? false : true
    );
  }

  /// Note: Gunakan startScreenRemoveAll untuk kembali ke halaman Navbar dari halaman lain
  static MainNavbarProvider read(BuildContext context) => context.read();
  static MainNavbarProvider watch(BuildContext context) => context.watch();
}