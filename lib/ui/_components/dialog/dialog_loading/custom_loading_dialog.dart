import 'package:flutter/material.dart';

import '../../../../../core/global_values/global_data.dart';
import '../../../../../core/utilities/functions/logger_func.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../future_state/on_loading_widget.dart';

void showCustomLoadingDialog(BuildContext context, {bool? showProgress}) {
  GlobalData.onShowLoadingDialog = true;
  showDialog(
    context: context,
    barrierDismissible: true,
    barrierColor: ThemeColors.secondary(context).withValues(alpha: .6),
    builder: (_) => Dialog(
      surfaceTintColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      child: OnLoadingState(showProgress: showProgress ?? false),
    )).then((_) {
      GlobalData.onShowLoadingDialog = false;
    },
  );
}

void hideCustomLoadingDialog(BuildContext context) {
  if (GlobalData.onShowLoadingDialog == true && Navigator.of(context).canPop()) {
    GlobalData.onShowLoadingDialog = false;
    Navigator.of(context).pop();
  } else {
    clog("Tidak bisa menutup dialog!");
  }
}