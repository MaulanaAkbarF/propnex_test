import 'dart:io';

import 'package:boilerplate_2026/core/utilities/functions/permission_func/hardware_permission.dart';
import 'package:boilerplate_2026/core/utilities/functions/permission_func/storage_permission.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../../ui/_components/dialog/dialog_button/permission_dialog.dart';
import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../constant_values/constant_enum.dart';
import '../../constant_values/constant_object.dart';
import '../../global_values/global_app_info.dart';
import '../../models/_utilities_models/model_image_dimension.dart';
import '../../state_management/providers/_utilities/ntp_provider.dart';
import '../../state_management/providers/auth/user_provider.dart';
import '../extensions/primitive_data/int_ext.dart';
import 'add_logs_func.dart';
import 'date_and_time_func.dart';
import 'logger_func.dart';

/// Fungsi untuk mendapatkan File gambar/video yang diambil dari kamera
Future<XFile?> getMediaFromCamera({BuildContext? context, bool? requestVideo}) async {
  try {
    bool hasPermission = await getCameraPermission(requestVideo: requestVideo);
    if (hasPermission){
      if (requestVideo != null && requestVideo){
        XFile? selectedMedia = await imagePicker.pickVideo(source: ImageSource.camera, preferredCameraDevice: CameraDevice.rear, maxDuration: Duration(hours: 24));
        return selectedMedia;
      } else {
        XFile? selectedMedia = await imagePicker.pickImage(source: ImageSource.camera, preferredCameraDevice: CameraDevice.rear, imageQuality: 100);
        return selectedMedia;
      }
    } else {
      if (context != null && context.mounted) showCustomCustomDialogPermission(context: context, getPermissionType: GetPermissionType.cameraDenied);
    }
    return null;
  } catch (e, s){
    clog('Terjadi masalah saat getMediaFromCamera: $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return null;
  }
}

/// Fungsi untuk mendapatkan File gambar/video yang diambil dari galeri ponsel
Future<XFile?> getMediaFromGallery({bool? accessVideoFromGallery}) async {
  try {
    bool hasPermission = await getGalleryPermissionLite(accessVideoFromGallery: accessVideoFromGallery);
    if (hasPermission){
      if (accessVideoFromGallery != null && accessVideoFromGallery){
        XFile? selectedImage = await imagePicker.pickVideo(source: ImageSource.gallery);
        return selectedImage;
      } else {
        XFile? selectedImage = await imagePicker.pickImage(source: ImageSource.gallery);
        return selectedImage;
      }
    }
    return null;
  } catch (e, s){
    clog('Terjadi masalah saat getMediaFromGallery: $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return null;
  }
}

/// Fungsi untuk mendapatkan beberapa File gambar/video sekaligus yang diambil dari galeri ponsel
Future<List<XFile>?> getMultiMediaFromGallery({BuildContext? context, int? limit}) async {
  try {
    bool hasPermission = await getCameraPermission();
    if (hasPermission){
      List<XFile>? selectedMedia = await imagePicker.pickMultiImage(limit: limit ?? 4, imageQuality: 100);
      return selectedMedia;
    } else {
      if (context != null && context.mounted) showCustomCustomDialogPermission(context: context, getPermissionType: GetPermissionType.cameraDenied);
    }
    return null;
  } catch (e, s){
    clog('Terjadi masalah saat getMediaFromCamera: $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return null;
  }
}

Future<File> getImageFileFromAssets(String path) async {
  final byteData = await rootBundle.load(path);
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/${path.split('/').last}');
  await file.writeAsBytes(byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes));
  return file;
}

/// Fungsi untuk menyimpan File gambar/video
Future<bool> saveFileToLocalStorage({required XFile file, ListMediaFolder? rootFolder, String? newFolder}) async {
  Directory? mainDirectory;
  String rootPath;
  try{
    if (rootFolder != null){
      bool hasPermission = await getExternalStoragePermission();
      if (hasPermission){
        mainDirectory = await getExternalStorageDirectory();
        if (mainDirectory != null){
          rootPath = '${mainDirectory.path.split('Android')[0]}${rootFolder.path}/${file.path}';
          if (newFolder != null) rootPath = '${mainDirectory.path.split('Android')[0]}${rootFolder.path}/$newFolder/${file.path}';
          final savedFile = await File(file.path).copy(rootPath);
          clog('File berhasil disimpan di: ${savedFile.path}');
          return true;
        } else {
          clog('Tidak mendapatkan External Direktori');
          return false;
        }
      } else {
        clog('Tidak diizinkan membaca file! Status: $hasPermission');
        return false;
      }
    } else {
      mainDirectory = await getApplicationDocumentsDirectory();
      rootPath = '${mainDirectory.path}/${file.name}';
      final savedFile = await File(file.path).copy(rootPath);
      clog('File berhasil disimpan di: ${savedFile.path}');
      return true;
    }
  } catch (e, s) {
    clog('Terjadi masalah saat menyimpan file ke Local Storage: $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return false;
  }
}

/// Menambahkan watermark pada foto
Future<File?> addWatermarkAndSave(BuildContext context, File? originalFile) async {
  if (originalFile == null || !await originalFile.exists()) return null;

  try {
    final bytes = await originalFile.readAsBytes();
    img.Image? image = img.decodeImage(bytes);
    if (image == null) return null;

    DateTime date = context.mounted ? await NtpProvider.read(context).getNtpTime() : DateTime.now();
    final userName = context.mounted ? UserProvider.read(context)?.user?.name : null;
    final watermarkText = "Foto oleh ${userName ?? 'Pengguna'} @$appNameText\n\nDiambil: ${formattedDate(null, date.toString(), returnFormat: 'd MMMM y HH:mm:ss')}";
    final int textX = image.width - 20;
    final int textY = image.height - 150;

    img.drawString(image, watermarkText, font: img.arial24, rightJustify: true, x: textX + 2, y: textY + 2, color: img.ColorRgb8(0, 0, 0));
    img.drawString(image, watermarkText, font: img.arial24, rightJustify: true, x: textX, y: textY, color: img.ColorRgb8(255, 255, 255));

    final watermarkedBytes = img.encodeJpg(image, quality: 92);
    final directory = await getTemporaryDirectory();
    final newPath = '${directory.path}/${appNameText.toLowerCase()}_watermark_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final File newFile = File(newPath);
    await newFile.writeAsBytes(watermarkedBytes);

    return newFile;
  } catch (e, s) {
    clog("Terjadi masalah saat menambahkan watermark: $e\n$s");
    await addLogApp(level: ListLogAppLevel.moderate.level, title: e.toString(), logs: s.toString());
    return null;
  }
}

/// Membaca dimensi gambar dari file dan menghitung ukuran target
/// dengan mempertahankan aspek rasio serta batas maksimal width = 700
Future<ImageDimensionRatioModel?> getImageTargetDimensions(File file, {int? requestedWidth}) async {
  try {
    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) {
      clog('Gagal decode gambar saat membaca dimensi: ${file.path}');
      return null;
    }

    final int originalWidth = image.width;
    final int originalHeight = image.height;
    int targetWidth = requestedWidth ?? originalWidth;
    if (targetWidth > 700) targetWidth = 700;

    int targetHeight = originalHeight;
    if (originalWidth > targetWidth) {
      final double ratio = targetWidth / originalWidth.toDouble();
      targetHeight = (originalHeight * ratio).round();
    }

    clog('Dimensi asli: ${originalWidth}x$originalHeight → Target: ${targetWidth}x$targetHeight');
    return ImageDimensionRatioModel(originalWidth: originalWidth, originalHeight: originalHeight, targetWidth: targetWidth, targetHeight: targetHeight);
  } catch (e, s) {
    clog('Error saat membaca dimensi gambar: $e\n$s');
    await addLogApp(level: ListLogAppLevel.moderate.level, title: e.toString(), logs: s.toString());
    return null;
  }
}

/// Fungsi untuk melakukan kompresi file gambar
Future<File> compressImage(File file, {int? width, int? quality, bool? keepCompress}) async {
  try {
    final fileSize = await file.length();
    // const int maxSizeInBytes = 2 * 1024 * 1024; // 2MB
    const int maxSizeInBytes = 1 * 1024 * 1024; // 1MB

    /// Jika file dibawah 1MB, gajadi dikompresi dan langsung dibalikin
    if (keepCompress == null || keepCompress == false){
      if (fileSize < maxSizeInBytes) {
        clog("Ukuran file hanya sebesar ${fileSize.readAsByte}. Tidak perlu dikompres");
        return file;
      }
    }

    final dimensions = await getImageTargetDimensions(file, requestedWidth: width);
    final compressedBytes = await compute(CompressedImageCompute.beginCompute, {
      'filePath': file.path,
      'width': dimensions?.targetWidth ?? 700,
      'quality': quality ?? 80,
    });
    final fileName = path.basenameWithoutExtension(file.path);
    final outputFile = File(path.join(File(file.path).parent.path, '${fileName}_compressed.jpg'));
    await outputFile.writeAsBytes(compressedBytes);

    final finalFileSize = await outputFile.length();
    clog('Ukuran sebelum dikompres: ${fileSize.readAsByte}\nUkuran setelah dikompres: ${finalFileSize.readAsByte}');
    return outputFile;
  } catch (e, s) {
    clog('Terjadi masalah saat mengompres gambar: $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return file;
  }
}

class CompressedImageCompute {
  static Uint8List beginCompute(Map<String, dynamic> params){
    final bytes = File(params['filePath']).readAsBytesSync();
    final image = img.decodeImage(bytes)!;
    return Uint8List.fromList(
      img.encodeJpg(img.copyResize(image, width: params['width']), quality: params['quality'])
    );
  }
}