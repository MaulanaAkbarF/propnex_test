import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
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
import '../container/dots_indicator.dart';

class MultiPhotoViewScreen extends StatefulWidget {
  final List<String>? imageUrls;
  final List<File>? fileImages;
  final double? aspectRatio;
  final int initialIndex;
  final String heroTag;
  final double? width;
  final double? height;

  const MultiPhotoViewScreen({
    super.key,
    this.imageUrls,
    this.fileImages,
    this.aspectRatio,
    this.initialIndex = 0,
    required this.heroTag,
    this.width,
    this.height,
  });

  @override
  State<MultiPhotoViewScreen> createState() => _MultiPhotoViewScreenState();
}

class _MultiPhotoViewScreenState extends State<MultiPhotoViewScreen> {
  late PageController _pageController;
  late int _currentIndex;
  late int _totalImages;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _totalImages = _getTotalImages();
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int _getTotalImages() {
    if (widget.imageUrls != null) return widget.imageUrls!.length;
    if (widget.fileImages != null) return widget.fileImages!.length;
    return 0;
  }

  void _previousImage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextImage() {
    if (_currentIndex < _totalImages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: setSystemUIOverlayStyle(context, SystemUIOverlayStyle.TRANSPARENT, setToGlobalSystemOverlay: false),
      child: Consumer<AppearanceSettingProvider>(
        builder: (context, provider, child) {
          if (provider.isTabletMode.condition) {
            if (getMediaQueryWidth(context) > provider.tabletModePixel.value) return _setTabletLayout(context);
            if (getMediaQueryWidth(context) < provider.tabletModePixel.value) return _setPhoneLayout(context);
          }
          return _setPhoneLayout(context);
        },
      ),
    );
  }

  Widget _setPhoneLayout(BuildContext context) {
    return CustomScaffold(
      canPop: true,
      useFullScreen: true,
      showBackButton: false,
      padding: EdgeInsets.zero,
      appBarText: "",
      fullScreenTextColor: Colors.white,
      backColor: Colors.white,
      body: _bodyWidget(context),
    );
  }

  Widget _setTabletLayout(BuildContext context) {
    return CustomScaffold(
      canPop: true,
      useFullScreen: true,
      showBackButton: false,
      padding: EdgeInsets.zero,
      appBarText: "",
      fullScreenTextColor: Colors.white,
      backColor: Colors.white,
      body: _bodyWidget(context),
    );
  }

  Widget _bodyWidget(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!_isZoomed) {
          Navigator.pop(context);
        }
      },
      child: Container(
        color: ThemeColors.typographyVeryHighContrast(context).withValues(alpha: .6),
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            Hero(
              tag: widget.heroTag,
              child: PageView.builder(
                controller: _pageController,
                physics: _isZoomed ? const NeverScrollableScrollPhysics() : const BouncingScrollPhysics(),
                itemCount: _totalImages,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                    _isZoomed = false;
                  });
                },
                itemBuilder: (context, index) {
                  return _MultiPhotoPageItem(
                    key: ValueKey('multi_photo_item_$index'),
                    onZoomChanged: (isZoomed) {
                      if (_isZoomed != isZoomed) setState(() => _isZoomed = isZoomed);
                    },
                    child: Center(
                      child: _buildImage(context, index),
                    ),
                  );
                },
              ),
            ),
            if (_currentIndex > 0 && !_isZoomed)
              Positioned(
                left: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _buildNavigationButton(icon: Icons.chevron_left, status: 3, onPressed: _previousImage),
                ),
              ),

            if (_currentIndex < _totalImages - 1 && !_isZoomed)
              Positioned(
                right: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _buildNavigationButton(icon: Icons.chevron_right, status: 1, onPressed: _nextImage),
                ),
              ),

            if (!_isZoomed)
              Positioned(
                left: 0,
                right: 0,
                bottom: 32,
                child: DotsIndicator(
                  currentPage: _currentIndex,
                  length: _totalImages,
                  activeColor: Colors.white,
                  inactiveColor: Colors.white.withValues(alpha: 0.3),
                  showCounter: true,
                ),
              ),

            Positioned(
              top: (Platform.isIOS ? getMediaQueryStatusBarHeight(context) : getMediaQueryStatusBarHeight(context) * .8) + 8,
              left: 12,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.4), shape: BoxShape.circle),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationButton({IconData? icon, required int status, required VoidCallback onPressed}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .5),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: ThemeColors.primary(context).withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: icon == null
          ? GestureDetector(
              onTap: () => onPressed(),
              child: RotatedBox(quarterTurns: status, child: loadImageAssetSVG(path: iconArrowUp, width: 28, height: 28)),
            )
          : GestureDetector(
              onTap: () => onPressed(),
              child: Container(
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .1), borderRadius: BorderRadius.circular(radiusCircle)),
                child: Icon(icon, size: 28, color: Colors.white),
              ),
            ),
    );
  }

  Widget _buildImage(BuildContext context, int index) {
    return Container(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: _getImageWidget(context, index),
    );
  }

  Widget _getImageWidget(BuildContext context, int index) {
    if (widget.imageUrls != null && widget.imageUrls!.isNotEmpty) {
      final imageUrl = widget.imageUrls![index];
      if (imageUrl.trim() != '' && imageUrl.contains("http")) {
        return widget.aspectRatio != null
            ? AspectRatio(
                aspectRatio: widget.aspectRatio!,
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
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
                imageUrl: imageUrl,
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
              );
      } else if (imageUrl.startsWith('assets/')) {
        return widget.aspectRatio != null
            ? AspectRatio(
                aspectRatio: widget.aspectRatio!,
                child: imageUrl.endsWith('.svg')
                    ? loadImageAssetSVG(path: imageUrl, fit: BoxFit.contain)
                    : loadImageAssetPNG(path: imageUrl, fit: BoxFit.contain),
              )
            : (imageUrl.endsWith('.svg')
                ? loadImageAssetSVG(path: imageUrl, fit: BoxFit.contain)
                : loadImageAssetPNG(path: imageUrl, fit: BoxFit.contain));
      } else {
        final file = File(imageUrl);
        if (file.existsSync()) {
          return widget.aspectRatio != null
              ? AspectRatio(
                  aspectRatio: widget.aspectRatio!,
                  child: Image.file(file, fit: BoxFit.contain),
                )
              : Image.file(file, fit: BoxFit.contain);
        }
      }
    }

    if (widget.fileImages != null && widget.fileImages!.isNotEmpty) {
      return widget.aspectRatio != null
          ? AspectRatio(
              aspectRatio: widget.aspectRatio!,
              child: Image.file(
                widget.fileImages![index],
                fit: BoxFit.contain,
              ),
            )
          : Image.file(
              widget.fileImages![index],
              fit: BoxFit.contain,
            );
    }

    return loadImageAssetPNG(
      path: avatarDummy,
      width: getMediaQueryWidth(context),
      height: getMediaQueryWidth(context),
      fit: BoxFit.contain,
    );
  }
}

class _MultiPhotoPageItem extends StatefulWidget {
  final Widget child;
  final ValueChanged<bool>? onZoomChanged;

  const _MultiPhotoPageItem({
    super.key,
    required this.child,
    this.onZoomChanged,
  });

  @override
  State<_MultiPhotoPageItem> createState() => _MultiPhotoPageItemState();
}

class _MultiPhotoPageItemState extends State<_MultiPhotoPageItem> with SingleTickerProviderStateMixin {
  late TransformationController _transformationController;
  late AnimationController _animationController;
  Animation<Matrix4>? _animation;
  TapDownDetails? _doubleTapDetails;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    _transformationController.addListener(_onTransformationChanged);
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 250))..addListener(() {
      if (_animation != null) _transformationController.value = _animation!.value;
    });
  }

  void _onTransformationChanged() {
    final scale = _transformationController.value.getMaxScaleOnAxis();
    final isZoomed = scale > 1.01;
    if (_isZoomed != isZoomed) {
      _isZoomed = isZoomed;
      widget.onZoomChanged?.call(isZoomed);
    }
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onTransformationChanged);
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
    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTapDetails = details,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 1.0,
        maxScale: 5.0,
        clipBehavior: Clip.hardEdge,
        child: SizedBox.expand(child: widget.child),
      ),
    );
  }
}
