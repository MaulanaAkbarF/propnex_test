import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constant_values/_setting_value/constant_log_app.dart';
import '../../../../../core/constant_values/constant_asset.dart';
import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../../core/utilities/functions/add_logs_func.dart';
import '../../../../../core/utilities/functions/logger_func.dart';
import '../../../../core/utilities/theme_configs/textstyles.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../../../ui/_components/media/media_widgets.dart';
import '../../custom_text/custom_text.dart';
import '../../divider/custom_divider.dart';
import '../dialog_button/dialog_one_button.dart';

class AdaptiveProgressIndicator extends StatelessWidget {
  const AdaptiveProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      return CupertinoActivityIndicator(color: ThemeColors.surface(context));
    } else {
      return CircularProgressIndicator(color: ThemeColors.surface(context));
    }
  }
}

class CustomDialogProccess extends StatelessWidget {
  final String? lottiePath;
  final String? imagePathPNG;
  final IconData? iconData;
  final double? sizeContentImages;
  final Color? colorContentImages;
  final String header;
  final String description;
  final TextStyle? headerTextStyle;
  final TextStyle? descriptionTextStyle;
  final Function onProcess;
  final String? onSuccessTextHeader;
  final String? onSuccessTextDescription;
  final Function(BuildContext)? onSuccessTap;
  final String? onFailedTextHeader;
  final String? onFailedTextDescription;
  final Function(BuildContext)? onFailedTap;

  const CustomDialogProccess({
    super.key,
    this.lottiePath,
    this.imagePathPNG,
    this.iconData,
    this.sizeContentImages,
    this.colorContentImages,
    required this.header,
    required this.description,
    this.headerTextStyle,
    this.descriptionTextStyle,
    required this.onProcess,
    this.onSuccessTextHeader,
    this.onSuccessTextDescription,
    this.onSuccessTap,
    this.onFailedTextHeader,
    this.onFailedTextDescription,
    this.onFailedTap,
  });

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        /// Kamu bisa menambahkan return false di akhir kode onProcess agar dialog yang ditampilkan selanjutnya adalah dialog gagal dan terdapat tombol untuk mengulangi proses upload
        /// Jika menambahkan return true atau tidak ada return di akhir kode onProcess, maka dialog yang ditampilkan selanjutnya adalah dialog berhasil
        final result = await onProcess();
        if (!context.mounted) return;
        Navigator.pop(context);
        if (result == true || result == null) {
          if (!context.mounted) return;
          await showDialog(context: context, builder: (context) => CustomDialogOneButton(header: onSuccessTextHeader ?? context.tr('dialog_upload.title_success'),
              headerTextStyle: TextStyles.large(context).copyWith(color: ThemeColors.green(context), fontWeight: FontWeight.bold),
            description: onSuccessTextDescription ?? context.tr('dialog_upload.description_success'), lottiePath: lottiePath != null ? lottieSuccess : null,
            acceptedOnTap: () async => onSuccessTap != null ? await onSuccessTap!(context) : Navigator.pop(context)));
        } else if (result == false) {
          if (!context.mounted) return;
          await showDialog(context: context, builder: (context) => CustomDialogOneButton(header: onFailedTextHeader ?? context.tr('dialog_upload.title_failed'),
              headerTextStyle: TextStyles.large(context).copyWith(color: ThemeColors.red(context), fontWeight: FontWeight.bold),
            description: onFailedTextDescription ?? context.tr('dialog_upload.description_failed'), lottiePath: lottiePath != null ? lottieFailed : null,
            acceptedOnTap: () async => onFailedTap != null ? await onFailedTap!(context) : Navigator.pop(context)));
        }
      } catch (e, s) {
        clog('Terjadi masalah pada onProcess di CustomDialogProccess: $e\n$s');
        await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
        if (context.mounted) Navigator.pop(context);
      }
    });

    return Dialog(
      surfaceTintColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      insetPadding: EdgeInsets.all(paddingPageMid),
      child: Align(
        alignment: Alignment.center,
        child: Container(
          decoration: BoxDecoration(
            color: ThemeColors.greyLowContrast(context),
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
                  CText(text: header, maxLines: 3, align: TextAlign.center, style: headerTextStyle ?? TextStyles.large(context).copyWith(color: ThemeColors.blue(context), fontWeight: FontWeight.bold)),
                  ColumnDivider(),
                  CText(text: description, align: TextAlign.center, style: descriptionTextStyle ?? TextStyles.medium(context).copyWith(color: ThemeColors.surface(context))),
                  ColumnDivider(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}