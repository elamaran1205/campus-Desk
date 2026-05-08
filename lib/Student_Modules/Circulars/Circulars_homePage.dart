import 'package:academic_project/Student_Modules/Circulars/Controller_Circulars.dart';
import 'package:academic_project/Student_Modules/Circulars/Detail_Circular.dart';
import 'package:academic_project/Student_Modules/Circulars/Model_Circular.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/app_fields.dart';
import 'package:academic_project/Utils/widgets/app_states.dart';
import 'package:academic_project/Utils/widgets/favorite_button.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CircularsHomePage extends StatelessWidget {
  final Gradient gradient;
  CircularsHomePage({super.key, required this.gradient});

  final ControllerCirculars controller = Get.put(ControllerCirculars());

  final List<String> years = [
    "All",
    for (int y = 2018; y <= DateTime.now().year; y++) y.toString(),
  ];

  final List<String> departments = [
    "All",
    "General",
    "Tamil",
    "English",
    "History",
    "Economics",
    "Commerce",
    "Business Administration",
    "Mathematics",
    "Physics",
    "Chemistry",
    "Computer Science",
    "Computer Applications",
    "BBA",
    "BCom",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: gradient)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          color: MyColors.background,
        ),
        title: Text(
          "Circulars",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: MyColors.background,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SlideFadeIn(
              child: AppSearchField(
                hintText: "Search Circulars",
                onChanged: (value) {
                  controller.searchQuery.value = value;
                  controller.applyFilters();
                },
              ),
            ),
            const SizedBox(height: 12),
            SlideFadeIn(
              delay: const Duration(milliseconds: 60),
              child: Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => AppDropdownField<String>(
                        labelText: "Year",
                        value: controller.selectedYear.value,
                        items: years
                            .map(
                              (y) => DropdownMenuItem(
                                value: y,
                                child: Text(
                                  y,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          controller.selectedYear.value = value ?? "All";
                          controller.applyFilters();
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Obx(
                      () => AppDropdownField<String>(
                        labelText: "Department",
                        value: controller.selectedDepartment.value,
                        items: departments
                            .map(
                              (d) => DropdownMenuItem(
                                value: d,
                                child: Text(
                                  d,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          controller.selectedDepartment.value = value ?? "All";
                          controller.applyFilters();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return Center(
                    child: CircularProgressIndicator(color: Colors.lightBlue),
                  );
                }
                if (controller.filteredCirculars.isEmpty) {
                  return const AnimatedBodySwitcher(
                    child: EmptyState(
                      icon: Icons.campaign,
                      title: "No circulars yet",
                      subtitle: "Try adjusting filters or search.",
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: controller.filteredCirculars.length,
                  itemBuilder: (context, index) {
                    final CircularModel c = controller.filteredCirculars[index];

                    return SlideFadeIn(
                      delay: Duration(milliseconds: 40 + (index * 35)),
                      child: Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: MyColors.surface1,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Get.to(
                              () => CircularDetailPage(
                                circular: c,
                                gradient: gradient,
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: gradient.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: ShaderMask(
                                    shaderCallback: gradient.createShader,
                                    child: const Icon(
                                      Icons.campaign,
                                      size: 22,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.title,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          _MetaChip(label: c.department),
                                          _MetaChip(label: c.year),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                FavoriteButton(
                                  resourceId: c.id,
                                  resourceType: "circular",
                                  title: c.title,
                                  fileUrl: c.fileUrl,
                                  department: c.department,
                                  uploadedByName: c.uploadedByName,
                                  iconSize: 20,
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 14,
                                  color: Colors.grey,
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
            ),
          ],
        ),
      ),
    );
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
