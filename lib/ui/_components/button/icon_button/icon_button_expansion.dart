import 'package:flutter/material.dart';

import '../../../../../core/constant_values/constant_asset.dart';
import '../../../../../core/constant_values/constant_int_and_double.dart';
import '../../../../core/utilities/theme_configs/themecolors.dart';
import '../../../../ui/_components/media/media_widgets.dart';
import '../../selected_item/expansion_tile.dart';

class IconButtonExpansion extends StatefulWidget {
  final bool? initiallyExpanded;
  final bool? isExpanded;
  final bool? enabled;
  final Widget? icon;
  final String? iconPath;
  final double? size;
  final double? buttonSize;
  final Color? iconColor;
  final ColorFilter? colorFilter;
  final Color? backgroundColor;
  final Color? splashColor;
  final Color? highlightColor;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final BoxBorder? border;
  final List<BoxShadow>? boxShadow;
  final Duration? duration;
  final Duration? reverseDuration;
  final Curve? curve;
  final String? tooltip;
  final ValueChanged<bool>? onExpansionChanged;
  final VoidCallback? onExpansionClicked;
  final VoidCallback? onTap;

  const IconButtonExpansion({
    super.key,
    this.initiallyExpanded,
    this.isExpanded,
    this.enabled,
    this.icon,
    this.iconPath,
    this.size,
    this.buttonSize,
    this.iconColor,
    this.colorFilter,
    this.backgroundColor,
    this.splashColor,
    this.highlightColor,
    this.padding,
    this.borderRadius,
    this.border,
    this.boxShadow,
    this.duration,
    this.reverseDuration,
    this.curve,
    this.tooltip,
    this.onExpansionChanged,
    this.onExpansionClicked,
    this.onTap,
  });

  @override
  State<IconButtonExpansion> createState() => IconButtonExpansionState();
}

class IconButtonExpansionState extends State<IconButtonExpansion> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late bool _isExpanded;

  bool get isExpanded => _isExpanded;

  @override
  void initState() {
    _isExpanded = widget.isExpanded ?? widget.initiallyExpanded ?? false;
    _controller = AnimationController(
      duration: widget.duration ?? const Duration(milliseconds: 500),
      reverseDuration: widget.reverseDuration ?? const Duration(milliseconds: 250),
      value: _isExpanded ? 1.0 : 0.0,
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: widget.curve ?? Curves.easeInOutCubic),
    );
    super.initState();
  }

  @override
  void didUpdateWidget(covariant IconButtonExpansion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != null && widget.isExpanded != oldWidget.isExpanded && widget.isExpanded != _isExpanded) {
      _isExpanded = widget.isExpanded!;
      _handleAnimationRotationWhenExpansionChanged(_isExpanded);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Menangani animasi rotasi ketika status ekspansi berubah
  void _handleAnimationRotationWhenExpansionChanged(bool isExpanded) {
    if (widget.onExpansionClicked != null) widget.onExpansionClicked!();
    if (isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  /// Menangani aksi ekspansi (EXPAND / COLLAPSE) secara manual via GlobalKey
  void handleExpansionAction(ExpansionActions action) {
    switch (action) {
      case ExpansionActions.expand:
        if (!_isExpanded) {
          setState(() {
            _isExpanded = true;
          });
          _handleAnimationRotationWhenExpansionChanged(true);
          widget.onExpansionChanged?.call(true);
        }
        break;
      case ExpansionActions.collapse:
        if (_isExpanded) {
          setState(() {
            _isExpanded = false;
          });
          _handleAnimationRotationWhenExpansionChanged(false);
          widget.onExpansionChanged?.call(false);
        }
        break;
    }
  }

  /// Melakukan toggle status ekspansi
  void toggle() {
    if (widget.enabled == false) return;
    final nextState = !_isExpanded;
    setState(() {
      _isExpanded = nextState;
    });
    _handleAnimationRotationWhenExpansionChanged(nextState);
    widget.onExpansionChanged?.call(nextState);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = widget.enabled ?? true;

    final Widget iconWidget = widget.icon ??
      loadImageAssetSVG(
        path: widget.iconPath ?? iconLogoSVG,
        width: widget.size ?? iconBtnSemiMid,
        height: widget.size ?? iconBtnSemiMid,
        colorFilter: widget.colorFilter ??
          (widget.iconColor != null ? ColorFilter.mode(widget.iconColor!, BlendMode.srcIn) : null),
      );

    final Widget rotatedIcon = AnimatedBuilder(
      animation: _rotationAnimation,
      builder: (context, child) => Transform.rotate(
        angle: _rotationAnimation.value * 3.14159,
        child: child,
      ),
      child: iconWidget,
    );

    Widget button = Material(
      color: widget.backgroundColor ?? Colors.transparent,
      type: widget.backgroundColor == null ? MaterialType.transparency : MaterialType.canvas,
      shape: widget.borderRadius != null
        ? RoundedRectangleBorder(
            borderRadius: widget.borderRadius!,
            side: widget.border != null && widget.border is Border
              ? (widget.border as Border).top
              : BorderSide.none,
          )
        : null,
      child: InkWell(
        onTap: isEnabled ? toggle : null,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(radiusCircle),
        splashColor: widget.splashColor ?? ThemeColors.primary(context).withValues(alpha: .05),
        highlightColor: widget.highlightColor ?? ThemeColors.primary(context).withValues(alpha: .3),
        child: Container(
          width: widget.buttonSize,
          height: widget.buttonSize,
          padding: widget.padding ?? const EdgeInsets.all(paddingNear * .5),
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            border: widget.border,
            boxShadow: widget.boxShadow,
          ),
          child: Center(child: rotatedIcon),
        ),
      ),
    );

    if (widget.tooltip != null) {
      button = Tooltip(
        message: widget.tooltip!,
        child: button,
      );
    }

    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: button,
    );
  }
}

/// Alias typedef untuk kemudahan pemanggilan sesuai konvensi Custom widgets
typedef CustomIconButtonExpansion = IconButtonExpansion;
typedef CustomIconButtonExpansionState = IconButtonExpansionState;
