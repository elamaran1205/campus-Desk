import 'package:academic_project/Student_Modules/Question_Papers/Controller_QuestionPapers.dart';
import 'package:academic_project/Student_Modules/Question_Papers/Detail_QuestionPaper.dart';
import 'package:academic_project/Student_Modules/Question_Papers/Model_QuestionPaper.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/app_fields.dart';
import 'package:academic_project/Utils/widgets/app_states.dart';
import 'package:academic_project/Utils/widgets/favorite_button.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class QuestionPaperHomePage extends StatelessWidget {
  final Gradient gradient;
  QuestionPaperHomePage({super.key, required this.gradient});

  final ControllerQuestionPapers controller = Get.put(
    ControllerQuestionPapers(),
  );

  final List<String> years = [
    "All",
    for (int y = 2018; y <= DateTime.now().year; y++) y.toString(),
  ];

  final List<String> departments = [
    "All",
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
          "Question Papers",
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
                hintText: "Search Question Papers",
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
                    child: CircularProgressIndicator(color: Colors.brown[100]),
                  );
                }
                if (controller.filteredQuestionPapers.isEmpty) {
                  return const AnimatedBodySwitcher(
                    child: EmptyState(
                      icon: Icons.description,
                      title: "No question papers yet",
                      subtitle: "Try adjusting filters or search.",
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: controller.filteredQuestionPapers.length,
                  itemBuilder: (context, index) {
                    final QuestionPaperModel paper =
                        controller.filteredQuestionPapers[index];

                    return SlideFadeIn(
                      delay: Duration(milliseconds: 40 + (index * 35)),
                      child: Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        color: MyColors.surface1,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Get.to(
                              () => QuestionPaperDetailPage(
                                paper: paper,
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
                                      Icons.description,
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
                                        paper.questionPaperTitle,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          _MetaChip(label: paper.department),
                                          _MetaChip(label: paper.semester),
                                          _MetaChip(label: paper.year),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                FavoriteButton(
                                  resourceId: paper.id,
                                  resourceType: "question_paper",
                                  title: paper.questionPaperTitle,
                                  fileUrl: paper.fileUrl,
                                  department: paper.department,
                                  uploadedByName: paper.uploadedByName,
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
