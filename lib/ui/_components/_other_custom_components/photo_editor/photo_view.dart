import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';

import '../../../../../core/state_management/providers/_settings/appearance_provider.dart';
import '../../../../../core/utilities/functions/convert_func/convert_system_value_func.dart';
import '../../../../../core/utilities/functions/media_query_func.dart';
import '../../../../core/constant_values/constant_asset.dart';
import '../../../../core/constant_values/constant_enum.dart';
import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../custom_scaffold/custom_scaffold.dart';
import '../../media/media_widgets.dart';

class PhotoViewScreen extends StatefulWidget {
  final String? imageUrl;
  final String? imageAssetPath;
  final File? fileImage;
  final Uint8List? imageBytes;
  final double? aspectRatio;
  final String heroTag;

  const PhotoViewScreen({
    super.key,
    this.imageUrl,
    this.imageAssetPath,
    this.fileImage,
    this.imageBytes,
    this.aspectRatio,
    required this.heroTag,
  });

  @override
  State<PhotoViewScreen> createState() => _PhotoViewScreenState();
}

class _PhotoViewScreenState extends State<PhotoViewScreen> with SingleTickerProviderStateMixin {
  late TransformationController _transformationController;
  late AnimationController _animationController;
  Animation<Matrix4>? _animation;
  TapDownDetails? _doubleTapDetails;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 250))..addListener(() {
      if (_animation != null) _transformationController.value = _animation!.value;
    });
  }

  @override
  void dispose() {
    _transformationController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    Matrix4 endMatrix;
    final currentMatrix = _transformationController.value;
    if (currentMatrix != Matrix4.identity()) {
      endMatrix = Matrix4.identity();
    } else {
      final position = _doubleTapDetails?.localPosition ?? Offset.zero;
      const double scale = 2.5;
      final tx = -position.dx * (scale - 1.0);
      final ty = -position.dy * (scale - 1.0);
      endMatrix = Matrix4.identity()..translateByDouble(tx, ty, 0.0, 1.0)..scaleByDouble(scale, scale, scale, 1.0);
    }

    _animation = Matrix4Tween(begin: currentMatrix, end: endMatrix).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));
    _animationController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: setSystemUIOverlayStyle(context, SystemUIOverlayStyle.ON_SURFACE, setToGlobalSystemOverlay: false),
      child: Consumer<AppearanceSettingProvider>(
        builder: (context, provider, child) {
          if (provider.isTabletMode.condition){
            if (getMediaQueryWidth(context) > provider.tabletModePixel.value) return _setTabletLayout(context);
            if (getMediaQueryWidth(context) < provider.tabletModePixel.value) return _setPhoneLayout(context);
          }
          return _setPhoneLayout(context);
        }
      ),
    );
  }

  Widget _setPhoneLayout(BuildContext context){
    return CustomScaffold(
      canPop: true,
      useSafeArea: false,
      useFullScreen: true,
      padding: EdgeInsets.zero,
      appBarText: context.tr('layout_widgets.preview_photo'),
      fullScreenTextColor: ThemeColors.surface(context),
      body: _bodyWidget(context),
    );
  }

  Widget _setTabletLayout(BuildContext context){
    return CustomScaffold(
      canPop: true,
      useSafeArea: false,
      useFullScreen: true,
      padding: EdgeInsets.zero,
      appBarText: context.tr('layout_widgets.preview_photo'),
      fullScreenTextColor: ThemeColors.surface(context),
      body: _bodyWidget(context),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    return Container(
      color: ThemeColors.onSurface(context),
      width: double.infinity,
      height: double.infinity,
      child: GestureDetector(
        onDoubleTapDown: (details) => _doubleTapDetails = details,
        onDoubleTap: _handleDoubleTap,
        child: InteractiveViewer(
          transformationController: _transformationController,
          minScale: 1.0,
          maxScale: 5.0,
          clipBehavior: Clip.hardEdge,
          child: SizedBox.expand(
            child: Center(
              child: Hero(
                tag: widget.heroTag,
                child: _buildImage(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    if (widget.imageBytes != null) {
      return Container(
        decoration: BoxDecoration(color: ThemeColors.primaryLowFill(context)),
        child: AspectRatio(aspectRatio: widget.aspectRatio ?? 1.0, child: Image.memory(widget.imageBytes!, fit: BoxFit.contain)),
      );
    }
    
    final effectiveAssetPath = widget.imageAssetPath ?? (widget.imageUrl != null && widget.imageUrl!.startsWith('assets/') ? widget.imageUrl : null);
    final isNetwork = widget.imageUrl != null && widget.imageUrl!.trim().isNotEmpty && widget.imageUrl!.contains("http");
    final effectiveFile = widget.fileImage ?? (widget.imageUrl != null && !isNetwork && effectiveAssetPath == null ? File(widget.imageUrl!) : null);

    return Container(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: isNetwork
        ? (widget.aspectRatio != null
            ? AspectRatio(
                aspectRatio: widget.aspectRatio!,
                child: CachedNetworkImage(
                  imageUrl: widget.imageUrl!,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => Center(
                    child: LoadingAnimationWidget.discreteCircle(
                      color: ThemeColors.typographyVeryHighContrast(context),
                      size: heightTall * 0.5,
                      secondRingColor: ThemeColors.typographyLowContrast(context),
                      thirdRingColor: ThemeColors.typographyVeryLowContrast(context),
                    ),
                  ),
                  errorWidget: (context, url, error) => loadImageAssetPNG(
                    path: imgEmptyPhotoPlaceholderPNG,
                    width: getMediaQueryWidth(context),
                    height: getMediaQueryWidth(context),
                    fit: BoxFit.contain,
                  ),
                ),
              )
            : CachedNetworkImage(
                imageUrl: widget.imageUrl!,
                fit: BoxFit.contain,
                placeholder: (context, url) => Center(
                  child: LoadingAnimationWidget.discreteCircle(
                    color: ThemeColors.typographyVeryHighContrast(context),
                    size: heightTall * 0.5,
                    secondRingColor: ThemeColors.typographyLowContrast(context),
                    thirdRingColor: ThemeColors.typographyVeryLowContrast(context),
                  ),
                ),
                errorWidget: (context, url, error) => loadImageAssetPNG(
                  path: imgEmptyPhotoPlaceholderPNG,
                  width: getMediaQueryWidth(context),
                  height: getMediaQueryWidth(context),
                  fit: BoxFit.contain,
                ),
              ))
        : effectiveFile != null && effectiveFile.existsSync()
          ? LoadImageXFile(file: XFile(effectiveFile.path), width: double.infinity, height: double.infinity, fit: BoxFit.contain)
          : effectiveAssetPath != null
            ? (effectiveAssetPath.endsWith('.svg')
                ? loadImageAssetSVG(path: effectiveAssetPath, fit: BoxFit.contain, width: getMediaQueryWidth(context), height: getMediaQueryWidth(context))
                : loadImageAssetPNG(path: effectiveAssetPath, fit: BoxFit.contain, width: getMediaQueryWidth(context), height: getMediaQueryWidth(context)))
            : loadImageAssetPNG(path: avatarDummy, width: getMediaQueryWidth(context), height: getMediaQueryWidth(context), fit: BoxFit.fill),
    );
  }
}
