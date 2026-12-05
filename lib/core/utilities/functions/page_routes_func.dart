import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

import '../../state_management/providers/_settings/preference_provider.dart';
import '../../state_management/providers/_utilities/navigator_provider.dart';
import 'logger_func.dart';

/// Swipe Transition
Future<T?> startScreenSwipe<T>(BuildContext context, Widget pages, {String? routeName, PageTransitionType? transition, Alignment? align, Curve? curve, int? durationMs}) {
  if (Platform.isIOS){
    return Navigator.push<T>(context, CupertinoPageRoute<T>(settings: RouteSettings(name: routeName), builder: (context) => pages));
  } else {
    return Navigator.push<T>(
      context,
      PreferenceSettingProvider.read(context).useAnimation.condition && PreferenceSettingProvider.read(context).pageTransition.condition
      ? PageTransition(
        settings: RouteSettings(name: routeName),
        type: transition ?? PageTransitionType.rightToLeftWithFade,
        alignment: align ?? Alignment.bottomCenter,
        curve: curve ?? Curves.easeOutCirc,
        isIos: Platform.isIOS,
        duration: Duration(milliseconds: durationMs ?? 400),
        reverseDuration: Duration(milliseconds: durationMs != null ? (durationMs * 0.5).toInt() : 200),
        child: pages,
      ) : MaterialPageRoute(settings: RouteSettings(name: routeName), builder: (context) => pages),
    );
  }
}

Future<T?> startScreenSwipeRepl<T>(BuildContext context, Widget pages, {String? routeName, PageTransitionType? transition, Alignment? align, Curve? curve, int? durationMs}) {
  if (Platform.isIOS){
    return Navigator.pushReplacement<T,T>(context, CupertinoPageRoute<T>(settings: RouteSettings(name: routeName), builder: (context) => pages));
  } else {
    return Navigator.pushReplacement<T,T>(
      context,
      PreferenceSettingProvider.read(context).useAnimation.condition && PreferenceSettingProvider.read(context).pageTransition.condition
      ? PageTransition(
        settings: RouteSettings(name: routeName),
        type: transition ?? PageTransitionType.rightToLeftWithFade,
        alignment: align ?? Alignment.bottomCenter,
        curve: curve ?? Curves.easeOutCirc,
        isIos: Platform.isIOS,
        duration: Duration(milliseconds: durationMs ?? 400),
        reverseDuration: Duration(milliseconds: durationMs != null ? (durationMs * 0.5).toInt() : 200),
        child: pages,
      ) : MaterialPageRoute(settings: RouteSettings(name: routeName), builder: (context) => pages),
    );
  }
}

/// Fade Transition
Future<T?> startScreenFade<T>(BuildContext context, Widget pages, {String? routeName, PageTransitionType? transition, Alignment? align, Curve? curve, int? durationMs}) {
  if (Platform.isIOS){
    return Navigator.push<T>(context, CupertinoPageRoute<T>(settings: RouteSettings(name: routeName), builder: (context) => pages));
  } else {
    return Navigator.push<T>(
      context,
      PreferenceSettingProvider.read(context).useAnimation.condition && PreferenceSettingProvider.read(context).pageTransition.condition
      ? PageTransition(
        settings: RouteSettings(name: routeName),
        type: transition ?? PageTransitionType.fade,
        alignment: align ?? Alignment.bottomCenter,
        curve: curve ?? Curves.easeInCubic,
        isIos: Platform.isIOS,
        duration: Duration(milliseconds: durationMs ?? 350),
        child: pages,
      ) : MaterialPageRoute(settings: RouteSettings(name: routeName), builder: (context) => pages),
    );
  }
}

Future<T?> startScreenFadeRepl<T>(BuildContext context, Widget pages, {String? routeName, PageTransitionType? transition, Alignment? align, Curve? curve, int? durationMs}) {
  if (Platform.isIOS){
    return Navigator.pushReplacement<T,T>(context, CupertinoPageRoute<T>(settings: RouteSettings(name: routeName), builder: (context) => pages));
  } else {
    return Navigator.pushReplacement<T,T>(
      context,
      PreferenceSettingProvider.read(context).useAnimation.condition && PreferenceSettingProvider.read(context).pageTransition.condition
      ? PageTransition(
        settings: RouteSettings(name: routeName),
        type: transition ?? PageTransitionType.fade,
        alignment: align ?? Alignment.bottomCenter,
        curve: curve ?? Curves.easeInCubic,
        isIos: Platform.isIOS,
        duration: Duration(milliseconds: durationMs ?? 350),
        child: pages,
      ) : MaterialPageRoute(settings: RouteSettings(name: routeName), builder: (context) => pages),
    );
  }
}

/// Fly Transition
Future<T?> startScreenFly<T>(BuildContext context, Widget pages, {String? routeName, PageTransitionType? transition, Alignment? align, Curve? curve, int? durationMs}) {
  if (Platform.isIOS){
    return Navigator.push<T>(context, CupertinoPageRoute<T>(settings: RouteSettings(name: routeName), builder: (context) => pages));
  } else {
    return Navigator.push<T>(
      context,
      PreferenceSettingProvider.read(context).useAnimation.condition && PreferenceSettingProvider.read(context).pageTransition.condition
      ? PageTransition(
        settings: RouteSettings(name: routeName),
        type: transition ?? PageTransitionType.bottomToTop,
        alignment: align ?? Alignment.bottomCenter,
        curve: curve ?? Curves.easeOutCirc,
        isIos: Platform.isIOS,
        duration: Duration(milliseconds: durationMs ?? 250),
        child: pages,
      ) : MaterialPageRoute(settings: RouteSettings(name: routeName), builder: (context) => pages),
    );
  }
}

Future<T?> startScreenFlyRepl<T>(BuildContext context, Widget pages, {String? routeName, PageTransitionType? transition, Alignment? align, Curve? curve, int? durationMs}) {
  if (Platform.isIOS){
    return Navigator.pushReplacement<T,T>(context, CupertinoPageRoute<T>(settings: RouteSettings(name: routeName), builder: (context) => pages));
  } else {
    return Navigator.pushReplacement<T,T>(
      context,
      PreferenceSettingProvider.read(context).useAnimation.condition && PreferenceSettingProvider.read(context).pageTransition.condition
      ? PageTransition(
        settings: RouteSettings(name: routeName),
        type: transition ?? PageTransitionType.bottomToTop,
        alignment: align ?? Alignment.bottomCenter,
        curve: curve ?? Curves.easeOutCirc,
        isIos: Platform.isIOS,
        duration: Duration(milliseconds: durationMs ?? 250),
        child: pages,
      ) : MaterialPageRoute(settings: RouteSettings(name: routeName), builder: (context) => pages),
    );
  }
}

/// Kamu bisa menambahkan jenis animasi lain di bawah ini selain dari ketiga jenis helper animasi di atas

/// Navigator Push untuk mengarahkan dan membuka halaman baru tanpa context
Future<T?>? startNavigatorPush<T>(Widget pages, {String? routeName, PageTransitionType? transition, Alignment? align, Curve? curve, int? durationMs}) {
  if (Platform.isIOS){
    return NavigatorProvider.state?.push<T>(CupertinoPageRoute<T>(settings: RouteSettings(name: routeName), builder: (context) => pages));
  } else {
    return NavigatorProvider.state?.push<T>(
      PageTransition(
        settings: RouteSettings(name: routeName),
        type: transition ?? PageTransitionType.rightToLeftWithFade,
        alignment: align ?? Alignment.bottomCenter,
        curve: curve ?? Curves.easeOutCirc,
        isIos: Platform.isIOS,
        duration: Duration(milliseconds: durationMs ?? 400),
        reverseDuration: Duration(milliseconds: durationMs != null ? (durationMs * 0.5).toInt() : 200),
        child: pages,
      ),
    );
  }
}

/// Navigasikan dan hapus semua stack navigasi.
/// Berguna untuk membersihkan sisa cache di halaman sebelumnya yang tidak akan mungkin diakses lagi via Navigator.pop
/// Pembersihan cache halaman dapat meningkatkan performa aplikasi dan RAM secara signifikan
Future<T?> startScreenRemoveAll<T>(BuildContext context, Widget pages, {String? routeName, PageTransitionType? transition, Alignment? align, Curve? curve, int? durationMs}) {
  if (Platform.isIOS){
    return Navigator.pushAndRemoveUntil<T>(context, CupertinoPageRoute<T>(settings: RouteSettings(name: routeName), builder: (context) => pages), (route) => false);
  } else {
    return Navigator.pushAndRemoveUntil<T>(
      context,
      PreferenceSettingProvider.read(context).useAnimation.condition && PreferenceSettingProvider.read(context).pageTransition.condition
      ? PageTransition(
        settings: RouteSettings(name: routeName),
        type: transition ?? PageTransitionType.rightToLeftWithFade,
        alignment: align ?? Alignment.bottomCenter,
        curve: curve ?? Curves.easeOutCirc,
        isIos: Platform.isIOS,
        duration: Duration(milliseconds: durationMs ?? 400),
        reverseDuration: Duration(milliseconds: durationMs != null ? (durationMs * 0.5).toInt() : 200),
        child: pages,
      ) : MaterialPageRoute(settings: RouteSettings(name: routeName), builder: (context) => pages), (route) => false,
    );
  }
}

/// Pop semua stack sampai menemukan route dengan nama [routeName] yang dituju.
/// Jika tidak ditemukan, akan berhenti di halaman pertama (root).
void startBackUntilScreen(BuildContext context, String routeName) {
  Navigator.popUntil(context, (route) {
    return route.settings.name == routeName || route.isFirst;
  });
}

/// Navigasikan dan hapus jumlah stack navigasi sebelumnya.
/// [DEPRECATED] Lebih disarankan menggunakan [startBackUntilScreen] jika kembali ke halaman yang sudah ada di stack,
/// atau [startScreenRemoveAll] jika ingin me-reset total stack.
@Deprecated('Gunakan startBackUntilScreen atau startScreenRemoveAll untuk navigasi yang lebih aman terhadap state & stack')
Future<T?> startScreenAndRemoveStack<T>(BuildContext context, Widget pages, int removeCount, {String? routeName, PageTransitionType? transition, Alignment? align, Curve? curve, int? durationMs}) {
  int removed = 0;
  if (Platform.isIOS){
    return Navigator.pushAndRemoveUntil<T>(context, CupertinoPageRoute<T>(settings: RouteSettings(name: routeName), builder: (context) => pages), (route) {
      if (removed < removeCount) {
        removed++;
        return false;
      }
      return true;
    });
  } else {
    return Navigator.pushAndRemoveUntil<T>(
      context,
      PreferenceSettingProvider.read(context).useAnimation.condition && PreferenceSettingProvider.read(context).pageTransition.condition
      ? PageTransition(
        settings: RouteSettings(name: routeName),
        type: transition ?? PageTransitionType.rightToLeftWithFade,
        alignment: align ?? Alignment.bottomCenter,
        curve: curve ?? Curves.easeOutCirc,
        isIos: Platform.isIOS,
        duration: Duration(milliseconds: durationMs ?? 400),
        reverseDuration: Duration(milliseconds: durationMs != null ? (durationMs * 0.5).toInt() : 200),
        child: pages,
      ) : MaterialPageRoute(settings: RouteSettings(name: routeName), builder: (context) => pages),
          (route) {
        if (removed < removeCount) {
          removed++;
          return false;
        }
        return true;
      }
    );
  }
}

/// Navigator Pop dan menghapus beberapa stack navigasi sebelumnya sesuai jumlah yang ditentukan
/// [DEPRECATED] Lebih disarankan menggunakan [startBackUntilScreen] jika kembali ke halaman tertentu dengan routeName,
/// atau [Navigator.pop] berurutan secara eksplisit untuk menutup dialog/bottomsheet dan halaman.
@Deprecated('Gunakan startBackUntilScreen atau Navigator.pop secara terstruktur untuk menghindari over-pop & race condition')
dynamic startBackMultiStackNavigation(BuildContext context, int removeCount, {dynamic value}){
  for (int i = 0; i < removeCount; i++){
    bool firstIteration = (i == 0);
    try {
      Navigator.pop(context, firstIteration ? value : null);
    } catch (e, s){
      clog("Terjadi masalah saat mencoba pop halaman. ${e.toString()}\n${s.toString()}");
      Navigator.maybePop(context, firstIteration ? value : null);
    }
  }
}

// void startNavigatorDialog<T>({
//   VoidCallback? declinedOnTap, required VoidCallback acceptedOnTap, String? title, String? description, String? declineText, String? acceptText,
//   Widget? dialog, PageTransitionType? transition, Alignment? align, Curve? curve, int? durationMs
// }) {
//   OverlayEntry? overlayEntry;
//   overlayEntry = OverlayEntry(builder: (context) => dialog ?? CustomDialogPermission(
//     header: 'Overlay',
//     description: 'Overlay Dialog',
//     declinedText: declineText ?? 'Kembali',
//     declinedOnTap: () => declinedOnTap != null? declinedOnTap() : overlayEntry?.remove(),
//     acceptedText: acceptText ?? 'Konfirmasi',
//     acceptedOnTap: () async {
//       try {
//         acceptedOnTap();
//       } catch (e, s) {
//         clog('Terjadi masalah saat acceptedOnTap: $e\n$s');
//         await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
//       } finally {
//         overlayEntry?.remove();
//       }
//     }
//   ));
//
//   NavigatorProvider.navigatorState?.overlay?.insert(overlayEntry);
// }