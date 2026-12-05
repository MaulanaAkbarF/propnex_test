import 'package:flutter/material.dart';

class HighlightTextModel {
  final String text;
  final VoidCallback onTap;

  HighlightTextModel({
    required this.text,
    required this.onTap,
  });
}