import 'package:flutter/material.dart';
import 'package:academic_project/Utils/widgets/app_buttons.dart';

class SubjectCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final Gradient gradient;
  final VoidCallback ontap;

  const SubjectCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.gradient,

    required this.ontap,
  });

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      borderRadius: BorderRadius.circular(24),
      onTap: ontap,
      child: Ink(
        width: 200,
        height: 200,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Hero(
                tag: "subject_icon_$title",
                child: Image.asset(imagePath, height: 70, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withOpacity(0.95),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
