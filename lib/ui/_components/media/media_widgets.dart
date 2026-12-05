import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constant_values/_setting_value/constant_log_app.dart';
import '../../../core/constant_values/constant_asset.dart';
import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/utilities/functions/add_logs_func.dart';
import '../../../core/utilities/functions/logger_func.dart';
import '../../../core/utilities/functions/page_routes_func.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../_other_custom_components/base_widget/advance_svg_widget.dart';
import '../_other_custom_components/photo_editor/photo_view.dart';

String getDefaultImageAssetPath() => 'assets/image/';

Image loadDefaultAppLogoPNG({double? sizeLogo}) {
  return Image.asset('assets/icon/logo.png', width: sizeLogo ?? 40, height: sizeLogo ?? 40);
}

SvgPicture loadDefaultAppLogoSVG({double? sizeLogo, ColorFilter? colorFilter}) {
  return SvgPicture.asset('assets/icon/logo.svg', width: sizeLogo ?? 40, height: sizeLogo ?? 40, colorFilter: colorFilter);
}

/// Fungsi untuk load gambar PNG dari assets
Image loadImageAssetPNG({required String path, double? width, double? height, Color? color, double? opacity, BoxFit? fit}) {
  return Image.asset(path, width: width ?? 20, height: height ?? 20, color: color?.withValues(alpha: opacity ?? 1.0), fit: fit ?? BoxFit.cover);
}

/// Fungsi untuk load gambar SVG dari assets
SvgPicture loadImageAssetSVG({required String path, double? width, double? height, ColorFilter? colorFilter, double? opacity, BoxFit? fit}) {
  return SvgPicture.asset(path, width: width ?? 20, height: height ?? 20, colorFilter: colorFilter, fit: fit ?? BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      clog('Terjadi masalah ketika loadImageAssetSVG: $error\n$stackTrace');
      addLogApp(level: ListLogAppLevel.severe.level, title: error.toString(), logs: stackTrace.toString());
      return Container(height: height ?? 40, width: width ?? 40, color: Colors.transparent, child: Center(child: loadDefaultAppLogoSVG(sizeLogo: 40)));
    },
  );
}

/// Fungsi untuk load image dari File menggunakan widget DecorationImage
DecorationImage loadDecorationImage({required String path, double? width, double? height, Color? color, double? opacity}) {
  return DecorationImage(image: AssetImage(path), fit: BoxFit.cover,
    onError: (context, e) {
      clog('Terjadi masalah ketika loadImageAssetSVG: $e');
      addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: '');
    },
  );
}

/// Fungsi untuk mendapatkan data aspek rasio (contoh: 4:3, 16:9) dari gambar dari internet
Future<double?> getImageAspectRatioFromUrl(String? url) async {
  if (url == null || url.trim() == '' || !url.contains("http")) return null;
  final imageStream = CachedNetworkImageProvider(url).resolve(const ImageConfiguration());
  final completer = Completer<ui.Image>();

  final listener = ImageStreamListener((ImageInfo info, bool synchronousCall) {
      if (!completer.isCompleted) completer.complete(info.image);
    },
    onError: (e, s) {
      if (!completer.isCompleted) completer.completeError(e, s);
    },
  );

  imageStream.addListener(listener);
  try {
    final ui.Image image = await completer.future;
    imageStream.removeListener(listener);
    image.dispose();
    return image.width / image.height;
  } catch (e, s) {
    clog("Terjadi masalah ketika getImageAspectRatioFromUrl: $e\n$s");
    return null;
  }
}

/// Widget untuk load image dari File
class LoadImageFile extends StatelessWidget {
  const LoadImageFile({
    super.key,
    required this.imageFile,
    this.width,
    this.height,
    this.fit,
  });

  final File imageFile;
  final double? width;
  final double? height;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    return Image.file(imageFile, width: width ?? 20, height: height ?? 20, fit: fit ?? BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        clog('Terjadi masalah ketika loadImageFile: $error\n$stackTrace');
        addLogApp(level: ListLogAppLevel.severe.level, title: error.toString(), logs: stackTrace.toString());
        return Container(height: height ?? 40, width: width ?? 40, color: Colors.transparent, child: Center(child: loadDefaultAppLogoSVG(sizeLogo: 40)));
      },
    );
  }
}

/// Widget untuk load gambar XFile yang diambil dari kamera atau galeri ponsel
class LoadImageXFile extends StatelessWidget {
  const LoadImageXFile({
    super.key,
    this.file,
    this.width,
    this.height,
    this.color,
    this.opacity,
    this.fit,
  });

  final XFile? file;
  final double? width;
  final double? height;
  final Color? color;
  final double? opacity;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    return Image.file(File(file?.path ?? ''), width: width ?? 100, height: height ?? 100, color: color?.withValues(alpha: opacity ?? 1.0), fit: fit ?? BoxFit.cover,
      errorBuilder: (context, e, s) {
        clog('Terjadi masalah ketika loadImageAssetXFile: $e\n$s');
        addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
        return Container(height: height ?? 40, width: width ?? 40, color: Colors.transparent, child: Center(child: loadDefaultAppLogoSVG(sizeLogo: 40)));
      },
    );
  }
}

/// Widget untuk load animasi dari Lottie
class LoadLottieAsset extends StatelessWidget {
  const LoadLottieAsset({
    super.key,
    required this.path,
    this.width,
    this.height,
  });

  final String path;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return loadDefaultAppLogoPNG();
  }
}

/// Widget untuk load gambar dari internet
class LoadImageNetwork extends StatelessWidget {
  const LoadImageNetwork({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit,
    this.colorFilter,
    this.blendMode,
    this.aspectRatio,
    this.onError,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final ColorFilter? colorFilter;
  final BlendMode? blendMode;
  final double? aspectRatio;
  final Widget? onError;

  @override
  Widget build(BuildContext context) {
    Widget wrapAspectRatio(Widget child) {
      if (aspectRatio != null) return AspectRatio(aspectRatio: aspectRatio!, child: child);
      return child;
    }

    if (imageUrl.trim() == '' && !imageUrl.contains("http")) {
      return wrapAspectRatio(
        onError ?? Container(
          height: aspectRatio == null ? (height ?? 100) : null,
          width: width ?? double.infinity, color: Colors.transparent, child: Center(child: loadDefaultAppLogoSVG(sizeLogo: 100))
        )
      );
    }

    if (imageUrl.endsWith('.svg')) {
      return wrapAspectRatio(
        SafeSvgNetworkWidget(
          url: imageUrl,
          width: width ?? 20,
          height: aspectRatio == null ? (height ?? 20) : null,
          fit: fit ?? BoxFit.cover,
          colorFilter: colorFilter,
          onError: onError,
        ),
      );
    }
    return wrapAspectRatio(
      Image.network(
        imageUrl,
        width: width ?? 20,
        height: aspectRatio == null ? (height ?? 20) : null,
        fit: fit ?? BoxFit.cover,
        colorBlendMode: blendMode,
        errorBuilder: (context, e, s) {
          clog('Terjadi masalah ketika loadImageNetwork: $e\n$s');
          addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
          return onError ?? Container(height: height ?? 40, width: width ?? 40, color: Colors.transparent, child: Center(child: loadDefaultAppLogoSVG(sizeLogo: 40)));
        },
      ),
    );
  }
}

/// Widget untuk load gambar profil dari internet (dan penanganan default profile kosong)
class LoadCircleImage extends StatelessWidget {
  const LoadCircleImage({
    super.key,
    this.imageUrl,
    this.imageAssetPath,
    this.fileImage,
    this.backgroundColor,
    this.useBorder,
    this.borderSize,
    this.radius = 20,
    this.containerRadius,
    this.usePhotoView = false,
    this.heroTag,
    this.hideHeroAnimationOnPush = false,
    this.hideHeroAnimationOnPop = false,
  });

  final String? imageUrl;
  final String? imageAssetPath;
  final File? fileImage;
  final Color? backgroundColor;
  final bool? useBorder;
  final double? borderSize;
  final double radius;
  final double? containerRadius;
  final bool usePhotoView;
  final String? heroTag;
  final bool hideHeroAnimationOnPush;
  final bool hideHeroAnimationOnPop;

  @override
  Widget build(BuildContext context) {
    String hero = heroTag ?? imageUrl ?? imageAssetPath ?? fileImage?.path ?? 'avatar_${DateTime.now().millisecondsSinceEpoch}';
    Widget fallbackImage(double size) {
      if (imageAssetPath != null) {
        if (imageAssetPath!.toLowerCase().endsWith('.svg')) return loadImageAssetSVG(path: imageAssetPath!, width: size, height: size);
        return loadImageAssetPNG(path: imageAssetPath!, width: size, height: size);
      }
      return loadImageAssetPNG(path: avatarDummy, width: size, height: size);
    }

    Widget defaultAvatar(double size) => loadImageAssetPNG(path: avatarDummy, width: size, height: size);

    Widget mainWidget = CircleAvatar(
      minRadius: radius,
      maxRadius: radius,
      backgroundColor: ThemeColors.onSurface(context),
      foregroundImage: imageUrl != null && imageUrl!.trim() != '' && imageUrl!.contains("http") ? NetworkImage(imageUrl!) : null,
      // onForegroundImageError: (e, s) => clog('Terjadi masalah saat loadCircleImage Foreground: $e\n$s'),
      // onBackgroundImageError: (e, s) => clog('Terjadi masalah saat loadCircleImage Background: $e\n$s'),
      child: fileImage != null
        ? ClipRRect(borderRadius: BorderRadiusGeometry.circular(radiusCircle), child: LoadImageXFile(file: XFile(fileImage!.path), width: double.infinity, height: double.infinity))
        : imageUrl == null || imageUrl!.trim() == ''
        ? fallbackImage(radius * 3)
        : defaultAvatar(radius * 3),
    );

    Widget customRadiusAvatar = Container(
      decoration: BoxDecoration(color: ThemeColors.primaryLowFill(context), borderRadius: BorderRadius.circular(containerRadius ?? radius)),
      child: fileImage != null
          ? ClipRRect(
        borderRadius: BorderRadius.circular(containerRadius ?? radius),
        child: LoadImageXFile(file: XFile(fileImage!.path), width: double.infinity, height: double.infinity),
      )
        : imageUrl != null && imageUrl!.trim() != '' && imageUrl!.contains("http")
        ? LoadImageNetwork(imageUrl: imageUrl!, width: radius, height: radius)
        : defaultAvatar(radius),
    );

    void openPhotoView() async {
      final value = await getImageAspectRatioFromUrl(imageUrl);
      if (context.mounted) {
        startScreenFade(context, PhotoViewScreen(
          imageUrl: imageUrl,
          imageAssetPath: imageAssetPath,
          fileImage: fileImage,
          heroTag: hero,
          aspectRatio: value,
        ));
      }
    }

    Widget wrapWithHeroAndTap(Widget child) {
      if (!usePhotoView) return child;
      return Hero(
        tag: hero,
        createRectTween: (begin, end) {
          if (hideHeroAnimationOnPush || hideHeroAnimationOnPop) return RectTween(begin: begin, end: begin);
          return RectTween(begin: begin, end: end);
        },
        child: GestureDetector(
          onTap: openPhotoView,
          child: child,
        ),
      );
    }

    final baseWidget = containerRadius != null ? customRadiusAvatar : mainWidget;
    final contentWidget = wrapWithHeroAndTap(baseWidget);

    if (useBorder != null && useBorder!){
      return Container(
        padding: EdgeInsets.all(borderSize ?? 5),
        decoration: BoxDecoration(
          color: ThemeColors.onSurface(context),
          borderRadius: BorderRadius.circular(containerRadius ?? radiusCircle),
          boxShadow: [
            BoxShadow(
              color: ThemeColors.primaryLowFillTransparent(context),
              offset: const Offset(0, 0),
              blurRadius: shadowBlurHigh,
              spreadRadius: shadowSpreadHigh * 1.5
            )
          ]
        ),
        child: contentWidget,
      );
    } else {
      return contentWidget;
    }
  }
}
