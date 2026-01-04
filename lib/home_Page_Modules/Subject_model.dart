import 'package:flutter/material.dart';

class Subject {
  final String title;
  final String subtitle;
  final String imagePath;
  final String info;
  final LinearGradient gradient;
  final VoidCallback ontap;

  Subject({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.info,
    required this.gradient,
    required this.ontap,
  });
}
