import 'package:app_settings/app_settings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constant_values/constant_enum.dart';
import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../../core/utilities/functions/system_func.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../../../ui/_components/media/media_widgets.dart';
import '../../button/button_progress/animation_progress.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';

Future<T?> showCustomCustomDialogPermission<T>({required BuildContext context, required GetPermissionType getPermissionType}) async {
  return await showDialog<T>(
    context: context,
    builder: (BuildContext context) {
      switch (getPermissionType) {
        case GetPermissionType.locationDisabled:
          return CustomDialogPermission(
            header: context.tr('dialog_permission.header_locationdisable'),
            description: context.tr('dialog_permission.description_locationdisable'),
            declinedText: context.tr('button_global.declined'),
            declinedOnTap: () => Navigator.pop(context),
            acceptedText: context.tr('button_global.open_setting'),
            acceptedOnTap: () async => tryOpenSettingFromCustomDialogPermission(context, AppSettingsType.location),
          );
        case GetPermissionType.locationDenied:
          return CustomDialogPermission(
            header: context.tr('dialog_permission.header_locationdenied'),
            description: context.tr('dialog_permission.description_locationdenied'),
            declinedText: context.tr('button_global.declined'),
            declinedOnTap: () => Navigator.pop(context),
            acceptedText: context.tr('button_global.ask_permission'),
            acceptedOnTap: () async => tryOpenSettingFromCustomDialogPermission(context, AppSettingsType.location),
            // acceptedOnTap: () async => await Geolocator.requestPermission().then((value) => Navigator.pop(context)),
          );
        case GetPermissionType.locationDeniedForever:
          return CustomDialogPermission(
            header: context.tr('dialog_permission.header_locationdeniedforever'),
            description: context.tr('dialog_permission.description_locationdeniedforever'),
            declinedText: context.tr('button_global.declined'),
            declinedOnTap: () => Navigator.pop(context),
            acceptedText: context.tr('button_global.open_setting'),
            acceptedOnTap: () async => tryOpenSettingFromCustomDialogPermission(context, AppSettingsType.settings),
          );
        case GetPermissionType.locationUnableToDetermine:
          return CustomDialogPermission(
            header: context.tr('dialog_permission.header_locationunabletodetermine'),
            description: context.tr('dialog_permission.description_locationunabletodetermine'),
            declinedText: context.tr('button_global.declined'),
            declinedOnTap: () => Navigator.pop(context),
            acceptedText: context.tr('button_global.open_setting'),
            acceptedOnTap: () async => tryOpenSettingFromCustomDialogPermission(context, AppSettingsType.settings),
          );
        case GetPermissionType.notificationDenied:
          return CustomDialogPermission(
            header: context.tr('dialog_permission.header_notificationdenied'),
            description: context.tr('dialog_permission.description_notificationdenied'),
            declinedText: context.tr('button_global.declined'),
            declinedOnTap: () => Navigator.pop(context),
            acceptedText: context.tr('button_global.open_setting'),
            acceptedOnTap: () async => tryOpenSettingFromCustomDialogPermission(context, AppSettingsType.notification),
          );
        case GetPermissionType.notificationFirebaseDenied:
          return CustomDialogPermission(
            header: context.tr('dialog_permission.header_notificationfirebasedenied'),
            description: context.tr('dialog_permission.description_notificationfirebasedenied'),
            declinedText: context.tr('button_global.declined'),
            declinedOnTap: () => Navigator.pop(context),
            acceptedText: context.tr('button_global.open_setting'),
            acceptedOnTap: () async => tryOpenSettingFromCustomDialogPermission(context, AppSettingsType.notification)
            // acceptedOnTap: () async => await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: true, provisional: false, criticalAlert: true, announcement: true).then((value) {
            //   fcmNotificationSetting = value;
            //   Navigator.pop(context);
            // }),
          );
        case GetPermissionType.cameraDenied:
          return CustomDialogPermission(
            header: context.tr('dialog_permission.header_cameradenied'),
            description: context.tr('dialog_permission.description_cameradenied'),
            declinedText: context.tr('button_global.declined'),
            declinedOnTap: () => Navigator.pop(context),
            acceptedText: context.tr('button_global.open_setting'),
            acceptedOnTap: () async => tryOpenSettingFromCustomDialogPermission(context, AppSettingsType.camera),
          );
        case GetPermissionType.galleryDenied:
          return CustomDialogPermission(
            header: context.tr('dialog_permission.header_gallerydenied'),
            description: context.tr('dialog_permission.description_gallerydenied'),
            declinedText: context.tr('button_global.declined'),
            declinedOnTap: () => Navigator.pop(context),
            acceptedText: context.tr('button_global.open_setting'),
            acceptedOnTap: () async => tryOpenSettingFromCustomDialogPermission(context, AppSettingsType.internalStorage),
          );
        default: Navigator.pop(context); return const SizedBox();
      }
    },
  );
}

class CustomDialogPermission extends StatelessWidget {
  final String? lottiePath;
  final String? imagePathPNG;
  final IconData? iconData;
  final double? sizeContentImages;
  final Color? colorContentImages;
  final String? header;
  final String? description;
  final String? declinedText;
  final String? acceptedText;
  final TextStyle? headerTextStyle;
  final TextStyle? descriptionTextStyle;
  final Function() declinedOnTap;
  final Function() acceptedOnTap;

  const CustomDialogPermission({
    super.key,
    this.lottiePath,
    this.imagePathPNG,
    this.iconData,
    this.sizeContentImages,
    this.colorContentImages,
    this.header,
    this.description,
    this.declinedText,
    this.acceptedText,
    this.headerTextStyle,
    this.descriptionTextStyle,
    required this.declinedOnTap,
    required this.acceptedOnTap,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      surfaceTintColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      insetPadding: EdgeInsets.all(paddingPageMid),
      child: Align(
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            color: ThemeColors.onSurface(context),
            borderRadius: BorderRadius.circular(radiusSquare),
            boxShadow: [
              BoxShadow(
                color: ThemeColors.grey(context).withValues(alpha: shadowOpacityMid),
                spreadRadius: shadowSpreadLow,
                blurRadius: shadowBlurHigh,
                offset: const Offset(0, shadowOffsetMid),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(paddingFar),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  lottiePath != null ? LoadLottieAsset(path: lottiePath!, width: sizeContentImages, height: sizeContentImages)
                    : imagePathPNG != null ? loadImageAssetPNG(path: imagePathPNG!, width: sizeContentImages, height: sizeContentImages, color: colorContentImages)
                    : iconData != null ? Icon(iconData, size: sizeContentImages, color: colorContentImages) : SizedBox(),
                  CText(text: header ?? context.tr('dialog_permission_extra.header_warning'), maxLines: 3, align: TextAlign.center,
                      style: headerTextStyle ?? TextStyles.large(context).copyWith(color: ThemeColors.danger(context), fontWeight: FontWeight.bold)),
                  ColumnDivider(),
                  CText(text: description ?? context.tr('dialog_permission_extra.description_click_blue'), align: TextAlign.center, style: descriptionTextStyle ?? TextStyles.medium(context).copyWith(color: ThemeColors.surface(context))),
                  ColumnDivider(),
                  AnimateProgressButton(
                    labelButton: declinedText,
                    labelButtonStyle: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold, color: ThemeColors.danger(context)),
                    labelProgress: context.tr('button_global.proccessing'),
                    containerColor: ThemeColors.danger(context),
                    containerOpacity: .1,
                    containerRadius: radiusSquare,
                    useShadow: false,
                    onTap: () async => declinedOnTap(),
                  ),
                  ColumnDivider(),
                  AnimateProgressButton(
                    labelButton: acceptedText,
                    labelProgress: context.tr('button_global.proccessing'),
                    containerRadius: radiusSquare,
                    onTap: () async => acceptedOnTap(),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}