import 'package:flutter/material.dart';

import '../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/functions/logger_func.dart';
import '../../../../core/utilities/functions/media_query_func.dart';
import '../../../core/utilities/theme_configs/themecolors.dart';
import '../../../ui/_components/media/media_widgets.dart';

class CustomStarRating extends StatefulWidget {
  final int score;
  final String iconRating;
  final Function(int rating)? onRatingTap;
  final bool? enable;
  final int maxStars;
  final double starSize;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final Color? activeColor;
  final Color? inactiveColor;

  const CustomStarRating({
    super.key,
    required this.score,
    required this.iconRating,
    this.enable = true,
    this.onRatingTap,
    this.maxStars = 5,
    this.starSize = 50,
    this.crossAxisSpacing = 7,
    this.mainAxisSpacing = 5,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  State<CustomStarRating> createState() => _CustomStarRatingState();
}

class _CustomStarRatingState extends State<CustomStarRating> with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;
  late int _currentScore;

  @override
  void initState() {
    super.initState();
    _currentScore = widget.score;
    _initAnimations();
  }

  void _initAnimations() {
    _controllers = List.generate(widget.maxStars, (index) => AnimationController(vsync: this, duration: const Duration(milliseconds: 300)));
    _animations = _controllers.map((controller) {
      return TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween<double>(begin: 1.0, end: 1.3).chain(CurveTween(curve: Curves.easeOut)),
          weight: 40,
        ),
        TweenSequenceItem(
          tween: Tween<double>(begin: 1.3, end: 0.9).chain(CurveTween(curve: Curves.easeInOut)),
          weight: 30,
        ),
        TweenSequenceItem(
          tween: Tween<double>(begin: 0.9, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)),
          weight: 30,
        ),
      ]).animate(controller);
    }).toList();
  }

  @override
  void didUpdateWidget(CustomStarRating oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      setState(() => _currentScore = widget.score);
    }
    if (oldWidget.maxStars != widget.maxStars) {
      for (final c in _controllers) {
        c.dispose();
      }
      _initAnimations();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _onStarTap(int index) {
    if (widget.enable == true){
      final rating = index + 1;
      setState(() => _currentScore = rating);

      for (int i = 0; i < rating; i++) {
        Future.delayed(Duration(milliseconds: i * 40), () {
          if (mounted) {
            _controllers[i].forward(from: 0);
          }
        });
      }

      widget.onRatingTap?.call(rating);
    } else {
      clog("Rating tidak bisa diubah");
    }
  }

  @override
  Widget build(BuildContext context) {
    final inactiveColor = widget.inactiveColor ?? ThemeColors.secondary(context).withValues(alpha: .2);

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: paddingFar, horizontal: paddingVeryFar * 1.5),
        constraints: BoxConstraints(maxWidth: getMediaQueryIsTablet(context) ? 70 * 5 : double.infinity),
        child: GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.maxStars,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.maxStars,
            crossAxisSpacing: widget.crossAxisSpacing,
            mainAxisSpacing: widget.mainAxisSpacing,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final isActive = index < _currentScore;
            return GestureDetector(
              onTap: () => _onStarTap(index),
              child: AnimatedBuilder(
                animation: _animations[index],
                builder: (context, child) => Transform.scale(scale: _animations[index].value, child: child),
                child: isActive
                  ? loadImageAssetSVG(
                    path: widget.iconRating,
                    width: widget.starSize,
                    height: widget.starSize,
                  ) : loadImageAssetSVG(
                  path: widget.iconRating,
                  width: widget.starSize,
                  height: widget.starSize,
                  colorFilter: ColorFilter.mode(inactiveColor, BlendMode.srcIn),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}