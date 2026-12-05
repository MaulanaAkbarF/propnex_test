import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../../core/global_values/global_data.dart';
import '../../../../core/services/http_services/exceptions.dart';
import '../../../../core/state_management/providers/_utilities/main_navbar_provider.dart';
import '../../../../core/state_management/providers/auth/user_provider.dart';
import '../../../../core/utilities/functions/logger_func.dart';
import '../../../../core/utilities/functions/page_routes_func.dart';
import '../../page_auth/login_screen.dart';
import '../../page_main/_global_pages/main_navbar_screen.dart';
import 'regular_bottom_sheet.dart';

void showExceptionModalBottomSheet(BuildContext context, Exception? e, DioException dioEx, String url, bool? showErrorBottomSheet) async {
  String? title;
  String? description;
  String? imagePath;
  String? labelButton;
  String? labelDeclinedButton;
  bool enableCapitalize = true;

  if (showErrorBottomSheet == null || showErrorBottomSheet == true) {
    if (e is UnauthorizedException) {
      title = "Sesi login berakhir";
      description = "Harap login kembali untuk menggunakan aplikasi.";
      labelButton = "Masuk kembali";
    } else  {
      title = "Terjadi masalah";
      description = "Sedang terjadi masalah di aplikasi";
    }

    await showRegularBottomSheet<dynamic>(
      context: context,
      title: title,
      description: description,
      imagePath: imagePath,
      exception: e.toString(),
      labelButton: labelButton,
      labelDeclineButton: labelDeclinedButton,
      enableCapitalize: enableCapitalize,
      axis: Axis.horizontal,
      onTap: () async {
        try {
          if (e is UnauthorizedException) {
            GlobalData.isUnautheticated = !GlobalData.isUnautheticated;
            await UserProvider.read(context)?.setAuth(null);
            if (!context.mounted) return;
            MainNavbarProvider.read(context).changePageIndex(context, 0);
            startScreenRemoveAll(context, const LoginScreen(showSavedAccount: true));
          } else {
            Navigator.maybePop(context);
          }
        } catch (e, s){
          clog('Tidak bisa kembali!\nMencoba kembali paksa.\nError: $e\n$s');
          if (context.mounted) {
            MainNavbarProvider.read(context).changePageIndex(context, 0);
            startScreenRemoveAll(context, const MainNavbarScreen());
          }
        }
      }
    ).then((value) async {
      if (e is UnauthorizedException){

      }
      GlobalData.isUnautheticated = false;
      GlobalData.isProfileIncompelite = false;
    });
  } else {
    clog("ERROR BOTTOM SHEET TIDAK DITAMPILKAN");
  }
}