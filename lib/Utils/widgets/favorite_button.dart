import 'package:academic_project/Utils/favorites_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FavoriteButton extends StatelessWidget {
  final String resourceId;
  final String resourceType;
  final String title;
  final String fileUrl;
  final String department;
  final String? uploadedByName;
  final double iconSize;
  final Color? activeColor;
  final Color? inactiveColor;

  const FavoriteButton({
    super.key,
    required this.resourceId,
    required this.resourceType,
    required this.title,
    required this.fileUrl,
    required this.department,
    this.uploadedByName,
    this.iconSize = 22,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    // Ensure controller is available
    Get.lazyPut<FavoritesController>(() => FavoritesController());
    final controller = FavoritesController.to;

    return Obx(() {
      final isFav = controller.isFavorite(resourceId);
      return IconButton(
        icon: Icon(
          isFav ? Icons.star : Icons.star_border,
          size: iconSize,
          color: isFav
              ? (activeColor ?? Colors.amber)
              : (inactiveColor ?? Colors.grey),
        ),
        onPressed: () {
          controller.toggleFavorite(
            resourceId: resourceId,
            resourceType: resourceType,
            title: title,
            fileUrl: fileUrl,
            department: department,
            uploadedByName: uploadedByName,
          );
        },
      );
    });
  }
}
