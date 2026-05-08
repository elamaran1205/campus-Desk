import 'package:academic_project/Student_Modules/Common/file_viewer_page.dart';
import 'package:academic_project/Utils/favorites_controller.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/app_states.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final FavoritesController _favoritesController = Get.find<FavoritesController>();

  @override
  void initState() {
    super.initState();
    _favoritesController.fetchFavorites();
  }

  @override
  Widget build(BuildContext context) {
    const gradient = LinearGradient(
      colors: [Color(0xFFEF6C00), Color(0xFFFFA726)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: gradient)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "My Favorites",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (_favoritesController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_favoritesController.favoritesList.isEmpty) {
          return const AnimatedBodySwitcher(
            child: EmptyState(
              icon: Icons.star_border,
              title: "No favorites yet",
              subtitle: "Tap the star icon on resources to add them here.",
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _favoritesController.favoritesList.length,
          itemBuilder: (context, index) {
            final fav = _favoritesController.favoritesList[index];
            return SlideFadeIn(
              delay: Duration(milliseconds: 40 + (index * 35)),
              child: Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                color: MyColors.surface1,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    final fileUrl = fav["fileUrl"] as String? ?? "";
                    final title = fav["title"] as String? ?? "Resource";
                    final fileType = _inferFileType(fileUrl);
                    Get.to(
                      () => FileViewerPage(
                        title: title,
                        url: fileUrl,
                        fileType: fileType,
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        // Type icon
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _typeColor(fav["resourceType"] as String? ?? ""),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _typeIcon(fav["resourceType"] as String? ?? ""),
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fav["title"] as String? ?? "",
                                style: Theme.of(context).textTheme.titleMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _MetaChip(
                                    label: fav["resourceType"] as String? ?? "",
                                  ),
                                  const SizedBox(width: 8),
                                  if (fav["department"] != null &&
                                      (fav["department"] as String).isNotEmpty)
                                    _MetaChip(
                                      label: fav["department"] as String,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                          onPressed: () => _favoritesController.removeFavoriteById(
                            fav["id"] as String? ?? fav["resourceId"] as String? ?? "",
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case "lab_manual":
        return Icons.menu_book;
      case "subject_material":
        return Icons.auto_stories;
      case "question_paper":
        return Icons.description;
      case "circular":
        return Icons.campaign;
      default:
        return Icons.star;
    }
  }

  Color _typeColor(String type) {
    switch (type) {
      case "lab_manual":
        return const Color(0xFF2F80ED);
      case "subject_material":
        return const Color(0xFFF2C94C);
      case "question_paper":
        return const Color(0xFFBCAAA4);
      case "circular":
        return const Color(0xFF81D4FA);
      default:
        return Colors.grey;
    }
  }

  String _inferFileType(String url) {
    final lower = url.toLowerCase();
    if (lower.contains(".pdf")) return "pdf";
    if (lower.contains(".jpg") || lower.contains(".jpeg") || lower.contains(".png")) return "image";
    return "pdf";
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  const _MetaChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: Colors.black54,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
