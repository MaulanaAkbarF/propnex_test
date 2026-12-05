import 'package:flutter/material.dart';

class ConditionalExpanded extends StatelessWidget {
  final bool isExpanded;
  final Widget child;

  const ConditionalExpanded({
    super.key,
    required this.isExpanded,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return isExpanded ? Expanded(child: child) : child;
  }
}