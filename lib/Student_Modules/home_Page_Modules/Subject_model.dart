import 'package:flutter/material.dart';

class Subject {
  final String title;
  final String imagePath;
  final LinearGradient gradient;
  final VoidCallback ontap;

  Subject({
    required this.title,
    required this.imagePath,
    required this.gradient,
    required this.ontap,
  });
}
