import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/constant_values/_setting_value/constant_appearance.dart';
import '../../core/constant_values/_setting_value/constant_permission.dart';
import '../../core/constant_values/constant_int_and_double.dart';
import '../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../core/state_management/providers/_settings/permission_provider.dart';
import '../../core/utilities/functions/media_query_func.dart';
import '../../core/utilities/theme_configs/textstyles.dart';
import '../../core/utilities/theme_configs/themecolors.dart';
import '../_components/custom_scaffold/custom_appbar.dart';
import '../_components/custom_scaffold/custom_scaffold.dart';
import '../_components/custom_text/custom_text.dart';
import '../_components/divider/custom_divider.dart';

class PermissionSettingScreen extends StatelessWidget {
  const PermissionSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => PermissionSettingProvider.read(context).getPermission());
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
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.permission_header'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      useSafeArea: true,
      appBar: appBarWidget(context: context, title: context.tr('setting_pages.permission_header'), showBackButton: true),
      body: _bodyWidget(context)
    );
  }

  Widget _bodyWidget(BuildContext context){
    return ListView(
      shrinkWrap: true,
      children: [
        Row(
          children: [
            Expanded(child: CText(text: context.tr('setting_pages.permission_list_title'), style: TextStyles.semiGiant(context).copyWith(fontWeight: FontWeight.w300))),
            IconButton(icon: Icon(Icons.app_registration_sharp, size: iconBtnMid), color: ThemeColors.surface(context), onPressed: () async => await openAppSettings()),
          ],
        ),
        _themeButton(context: context, label: context.tr('setting_pages.permission_location_label'), desc: context.tr('setting_pages.permission_location_desc'), status: PermissionSettingProvider.watch(context).locationPermission.text(context),
            icon: Icons.share_location, onTap: () => PermissionSettingProvider.read(context).requestLocationPermission(context: context)),
        _themeButton(context: context, label: context.tr('setting_pages.permission_notification_label'), desc: context.tr('setting_pages.permission_notification_desc'), status: PermissionSettingProvider.watch(context).notificationPermission.text(context),
            icon: Icons.circle_notifications_outlined, onTap: () => PermissionSettingProvider.read(context).getNotificationPermissionStatus(context: context)),
        _themeButton(context: context, label: context.tr('setting_pages.permission_camera_label'), desc: context.tr('setting_pages.permission_camera_desc'), status: PermissionSettingProvider.watch(context).cameraPermission.text(context),
            icon: Icons.camera_enhance_outlined, onTap: () => PermissionSettingProvider.read(context).getCameraPermissionStatus()),
        _themeButton(context: context, label: context.tr('setting_pages.permission_gallery_label'), desc: context.tr('setting_pages.permission_gallery_desc'), status: PermissionSettingProvider.watch(context).galleryPermission.text(context),
            icon: Icons.photo_camera_back_outlined, onTap: () => PermissionSettingProvider.read(context).getGalleryPermissionStatus()),
        _themeButton(context: context, label: context.tr('setting_pages.permission_storage_label'), desc: context.tr('setting_pages.permission_storage_desc'), status: PermissionSettingProvider.watch(context).storagePermission.text(context),
            icon: Icons.sd_storage_outlined, onTap: () => PermissionSettingProvider.read(context).getStoragePermissionStatus()),
        ColumnDivider(),
      ],
    );
  }

  // Widget _themeButton({required BuildContext context, required String label, required String desc, required String status, required String imagePath, required VoidCallback onTap}){
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: paddingNear),
  //     child: GestureDetector(
  //       onTap: () => onTap(),
  //       child: SizedBox(
  //         height: kIsWeb ? AppearanceSettingProvider.read(context).fontSizeString.value * 16 : AppearanceSettingProvider.read(context).fontSizeString.value * 9,
  //         child: Stack(
  //           children: [
  //             ClipRRect(borderRadius: BorderRadius.circular(radiusSquare),
  //               child: Opacity(opacity: .7, child: ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
  //                 child: loadImageAssetPNG(path: imagePath, width: getMediaQueryWidth(context), height: kIsWeb
  //                     ? AppearanceSettingProvider.read(context).fontSizeString.value * 16
  //                     : AppearanceSettingProvider.read(context).fontSizeString.value * 9)))),
  //             Padding(
  //               padding: const EdgeInsets.all(paddingMid),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   CText(text: label, maxLines: 1, style: TextStyles.semiGiant(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
  //                   CText(text: desc, maxLines: 2, style: TextStyles.medium(context).copyWith(color: Colors.white)),
  //                   CText(text: status, maxLines: 2, style: TextStyles.medium(context).copyWith(
  //                       fontStyle: FontStyle.italic,
  //                       fontWeight: FontWeight.bold,
  //                       color: status == ListNotificationPermission.denied.text ? Colors.red : status == ListNotificationPermission.authorized.text ? Colors.green : Colors.white
  //                   )),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _themeButton({required BuildContext context, required String label, required String desc, required String status, required IconData icon, required VoidCallback onTap}){
    return Padding(
      padding: const EdgeInsets.only(bottom: paddingNear),
      child: GestureDetector(
        onTap: () => onTap(),
        child: Container(
          padding: EdgeInsets.all(paddingMid),
          decoration: BoxDecoration(
            color: ThemeColors.primaryLowFillTransparent(context),
            borderRadius: BorderRadius.circular(radiusTriangle),
            // border: Border.all(color: ThemeColors.primary(context).withValues(alpha: .5))
          ),
          child: Row(
            children: [
              Icon(icon, size: iconBtnMid),
              RowDivider(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CText(text: label, maxLines: 1, style: TextStyles.large(context).copyWith(
                          color: ThemeColors.typographyVeryHighContrast(context),
                          fontWeight: FontWeight.bold,
                          fontFamily: ListFontType.urbanist.label
                        )),
                        RowDivider(space: spaceVeryNear),
                      ],
                    ),
                    CText(text: desc, maxLines: 3, style: TextStyles.medium(context)),
                    CText(text: status, maxLines: 2, style: TextStyles.medium(context).copyWith(
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.bold,
                      color: status != ListNotificationPermission.authorized.text(context) ? Colors.red : Colors.green
                    ))
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}