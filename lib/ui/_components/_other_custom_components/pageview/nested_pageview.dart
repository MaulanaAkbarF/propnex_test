import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/global_values/global_main_navbar.dart';
import '../../../../../core/state_management/providers/_utilities/main_navbar_provider.dart';

class NestedPageViewTabBarView extends StatefulWidget {
  final TabController tabController;
  final List<Widget> children;

  const NestedPageViewTabBarView({
    super.key,
    required this.tabController,
    required this.children,
  });

  @override
  State<NestedPageViewTabBarView> createState() => NestedPageViewTabBarViewState();
}

class NestedPageViewTabBarViewState extends State<NestedPageViewTabBarView> {
  double? _dragStartX;
  double? _dragStartY;
  double? _lastDragX;
  bool _isDragging = false;
  bool _isVerticalScroll = false;
  int? _startTab;

  double _calculateAngle(double dx, double dy) {
    double radians = math.atan2(dx, -dy);
    double degrees = radians * 180 / math.pi;
    if (degrees < 0) {
      degrees += 360;
    }
    return degrees;
  }

  void _resetDragState() {
    _dragStartX = null;
    _dragStartY = null;
    _lastDragX = null;
    _isDragging = false;
    _isVerticalScroll = false;
    _startTab = null;
  }

  @override
  Widget build(BuildContext context) {
    final mainNavbarProvider = MainNavbarProvider.watch(context);

    return Listener(
      onPointerDown: (event) {
        _dragStartX = event.position.dx;
        _dragStartY = event.position.dy;
        _lastDragX = event.position.dx;
        _isDragging = false;
        _isVerticalScroll = false;
        _startTab = widget.tabController.index;
      },
      onPointerMove: (event) {
        if (_dragStartX == null || _dragStartY == null || _lastDragX == null || _startTab == null) return;
        if (_isDragging || _isVerticalScroll) return;

        final deltaX = event.position.dx - _dragStartX!;
        final deltaY = event.position.dy - _dragStartY!;
        final distance = math.sqrt(deltaX * deltaX + deltaY * deltaY);

        const minDetectDistance = 10.0;
        if (distance < minDetectDistance) return;

        final angle = _calculateAngle(deltaX, deltaY);

        if ((angle > 135.0 && angle < 225.0) || (angle < 45.0 || angle > 315.0)) {
          _isVerticalScroll = true;
          return;
        }

        final currentTab = widget.tabController.index;
        final currentPageIndex = mainNavbarProvider.selectedIndex;
        const threshold = 30.0;

        if (currentTab == 0 && _startTab == 0 && deltaX > threshold) {
          if (angle >= 45.0 && angle <= 135.0) {
            if (currentPageIndex > 0) {
              _isDragging = true;
              mainNavbarProvider.animatePageIndex(context, currentPageIndex - 1);
            }
          }
        }

        if (currentTab == widget.children.length - 1 && _startTab == widget.children.length - 1 && deltaX < -threshold) {
          if (angle >= 225.0 && angle <= 315.0) {
            if (currentPageIndex < GlobalMainNavbarList(context).listBottomNavbar.length - 1) {
              _isDragging = true;
              mainNavbarProvider.animatePageIndex(context, currentPageIndex + 1);
            }
          }
        }

        _lastDragX = event.position.dx;
      },
      onPointerUp: (event) => _resetDragState(),
      onPointerCancel: (event) => _resetDragState(),
      child: TabBarView(controller: widget.tabController, children: widget.children),
    );
  }
}