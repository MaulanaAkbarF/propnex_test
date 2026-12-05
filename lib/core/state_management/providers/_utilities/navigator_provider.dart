import 'package:flutter/material.dart';

class NavigatorProvider{
  static final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  static GlobalKey<NavigatorState> get navigatorKey => _navigatorKey;

  static BuildContext? get context => _navigatorKey.currentContext;
  static Widget? get widget => _navigatorKey.currentWidget;
  static NavigatorState? get state => _navigatorKey.currentState;
}