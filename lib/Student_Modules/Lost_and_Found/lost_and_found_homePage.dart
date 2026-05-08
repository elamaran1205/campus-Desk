import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/app_states.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:academic_project/Student_Modules/Lost_and_Found/Controller_LostAndFound.dart';
import 'package:academic_project/Student_Modules/Lost_and_Found/Model_LostAndFound.dart';

class LostAndFoundPage extends StatelessWidget {
  final Gradient gradient;

  LostAndFoundPage({super.key, required this.gradient});

  final ControllerLostAndFound controller = Get.put(
    ControllerLostAndFound(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: gradient)),
        title: const Text(
          "Lost & Found",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: MyColors.background,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.allPosts.isEmpty) {
            return const AnimatedBodySwitcher(
              child: EmptyState(
                icon: Icons.inventory_2_outlined,
                title: "No Lost & Found posts",
                subtitle: "Check back later.",
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.fetchPosts,
            child: ListView.builder(
              itemCount: controller.allPosts.length,
              itemBuilder: (context, index) {
                final LostAndFoundModel post = controller.allPosts[index];
                return SlideFadeIn(
                  delay: Duration(milliseconds: 40 + (index * 35)),
                  child: _LostFoundCard(gradient: gradient, post: post),
                );
              },
            ),
          );
        }),
      ),
    );
  }
}

class _LostFoundCard extends StatelessWidget {
  final Gradient gradient;
  final LostAndFoundModel post;

  const _LostFoundCard({
    required this.gradient,
    required this.post,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      decoration: BoxDecoration(
        color: MyColors.surface1,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Header (like Insta)
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.campaign, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    post.staffName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 🔹 Big image area (Insta-style)
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(0),
              topRight: Radius.circular(0),
            ),
            child: AspectRatio(
              aspectRatio: 1 / 1,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: gradient.withOpacity(0.12),
                ),
                child: post.imageUrl.trim().isEmpty
                    ? const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 54,
                          color: Colors.white70,
                        ),
                      )
                    : Image.network(
                        post.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(
                              Icons.broken_image_outlined,
                              size: 54,
                              color: Colors.white70,
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                      ),
              ),
            ),
          ),

          // 🔹 Description + reporting info
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.description,
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),

                const SizedBox(height: 14),

                // 📍 Reporting area
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Report Centre:\n${post.reportCentre}",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// Uploader info
                if (post.uploadedByName != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: MyColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Uploaded by",
                          style: TextStyle(
                            fontSize: 11,
                            color: MyColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          post.uploadedByName!,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        if (post.uploadedByDepartment != null)
                          Text(post.uploadedByDepartment!, style: const TextStyle(fontSize: 11, color: MyColors.textSecondary)),
                        if (post.uploadedByEmail != null && post.uploadedByEmail!.isNotEmpty)
                          Row(
                            children: [
                              Icon(Icons.email_outlined, size: 11, color: MyColors.textSecondary),
                              const SizedBox(width: 4),
                              Expanded(child: Text(post.uploadedByEmail!, style: const TextStyle(fontSize: 11, color: MyColors.textSecondary))),
                            ],
                          ),
                        if (post.uploadedByPhone != null && post.uploadedByPhone!.isNotEmpty)
                          Row(
                            children: [
                              Icon(Icons.phone_outlined, size: 11, color: MyColors.textSecondary),
                              const SizedBox(width: 4),
                              Text(post.uploadedByPhone!, style: const TextStyle(fontSize: 11, color: MyColors.textSecondary)),
                            ],
                          ),
                        if (post.uploadedAt != null)
                          Text(
                            "${post.uploadedAt!.day}/${post.uploadedAt!.month}/${post.uploadedAt!.year}",
                            style: const TextStyle(fontSize: 11, color: MyColors.textSecondary),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
