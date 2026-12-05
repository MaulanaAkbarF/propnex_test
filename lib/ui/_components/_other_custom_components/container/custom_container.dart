import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/constant_values/constant_enum.dart';
import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';

class CustomContainerInfo extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;
  final double? paddingSize;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderSize;
  final BorderRadiusGeometry? borderRadius;
  final bool? useShadow;
  final Color? shadowColor;
  final Offset? shadowOffset;
  final double? shadowBlurRadius;
  final Gradient? gradient;
  final List<Color>? gradientColors;
  final GradientType? gradientType;
  final AlignmentGeometry? gradientBegin;
  final AlignmentGeometry? gradientEnd;
  final AlignmentGeometry? gradientCenter;
  final double? gradientRadius;
  final List<double>? gradientStops;
  final TileMode? gradientTileMode;
  final double? gradientStartAngle;
  final double? gradientEndAngle;

  const CustomContainerInfo({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.margin,
    this.paddingSize,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.borderSize,
    this.borderRadius,
    this.useShadow = true,
    this.shadowColor,
    this.shadowOffset,
    this.shadowBlurRadius,
    this.gradient,
    this.gradientColors,
    this.gradientType = GradientType.LINEAR,
    this.gradientBegin,
    this.gradientEnd,
    this.gradientCenter,
    this.gradientRadius,
    this.gradientStops,
    this.gradientTileMode,
    this.gradientStartAngle,
    this.gradientEndAngle,
  });

  Gradient? _getGradient() {
    if (gradient != null) return gradient;
    if (gradientColors != null && gradientColors!.isNotEmpty) {
      switch (gradientType ?? GradientType.LINEAR) {
        case GradientType.RADIAL:
          return RadialGradient(
            colors: gradientColors!,
            stops: gradientStops,
            center: gradientCenter ?? Alignment.center,
            radius: gradientRadius ?? 0.5,
            tileMode: gradientTileMode ?? TileMode.clamp,
          );
        case GradientType.SWEEP:
          return SweepGradient(
            colors: gradientColors!,
            stops: gradientStops,
            center: gradientCenter ?? Alignment.center,
            startAngle: gradientStartAngle ?? 0.0,
            endAngle: gradientEndAngle ?? math.pi * 2,
            tileMode: gradientTileMode ?? TileMode.clamp,
          );
        case GradientType.LINEAR:
          return LinearGradient(
            colors: gradientColors!,
            stops: gradientStops,
            begin: gradientBegin ?? Alignment.topLeft,
            end: gradientEnd ?? Alignment.bottomRight,
            tileMode: gradientTileMode ?? TileMode.clamp,
          );
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = _getGradient();
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? EdgeInsets.all(paddingSize ?? paddingMid),
      decoration: BoxDecoration(
        color: effectiveGradient != null ? null : (backgroundColor ?? ThemeColors.onSurface(context)),
        gradient: effectiveGradient,
        borderRadius: borderRadius ?? BorderRadius.circular(radiusTriangle * .9),
        border: Border.all(color: borderColor ?? Colors.transparent, width: borderSize ?? 2),
        boxShadow: useShadow == false ? [] : shadowColor == null ? [
          BoxShadow(
            color: ThemeColors.primaryLowFillTransparent(context),
            offset: const Offset(0, 3),
            blurRadius: shadowBlurHigh * 1.5,
            spreadRadius: shadowSpreadHigh
          ),
        ] : [
          BoxShadow(
            color: shadowColor!,
            offset: shadowOffset ?? const Offset(0, 1),
            blurRadius: shadowBlurRadius ?? shadowBlurLow,
            spreadRadius: shadowSpreadHigh
          ),
        ],
      ),
      child: child,
    );
  }
}

class CheckCompletedContainer extends StatelessWidget {
  final Widget child;

  const CheckCompletedContainer({
    super.key,
    required this.child
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(paddingNear * .4),
      decoration: BoxDecoration(
        color: ThemeColors.primary(context),
        borderRadius: BorderRadius.circular(radiusCircle)
      ),
      child: Container(
        padding: EdgeInsets.all(paddingNear * .25),
        decoration: BoxDecoration(
            color: ThemeColors.onSurface(context),
            borderRadius: BorderRadius.circular(radiusCircle)
        ),
        child: Container(
          decoration: BoxDecoration(
            color: ThemeColors.primary(context),
            borderRadius: BorderRadius.circular(radiusCircle)
          ),
          child: child)
      )
    );
  }
}

class DraggableTopContainerLayout extends StatelessWidget {
  const DraggableTopContainerLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: paddingNear),
        child: Container(
          width: 32,
          height: 4,
          decoration: BoxDecoration(
            color: ThemeColors.primaryLowFillTransparent(context),
            borderRadius: BorderRadius.circular(radiusCircle)
          ),
        ),
      ),
    );
  }
}


