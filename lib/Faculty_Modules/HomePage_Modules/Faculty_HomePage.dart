import 'package:academic_project/Faculty_Modules/Add_LabManual/Add_LabManual_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_Lost_and_Found/Add_LostAndFound_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_QustionPaper_Modules/Add_QuestionPaper_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_SubjectMaterial/Add_SubjectMaterial_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_Circular/Add_Circular_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Faculty_Profile/faculty_profile_page.dart';
import 'package:academic_project/Faculty_Modules/HomePage_Modules/facultyHomePage_Drawer.dart';
import 'package:academic_project/Faculty_Modules/Resource_Management/resource_management_page.dart';
import 'package:academic_project/Faculty_Modules/Student_List/view_student_list_page.dart';
import 'package:academic_project/SplashScreen_Modules/create_student_account.dart';

import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/dashboard_stats_controller.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/app_fields.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:academic_project/Student_Modules/home_Page_Modules/Subject_model.dart';
import 'package:academic_project/Student_Modules/home_Page_Modules/subject_Container.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FacultyHomepage extends StatefulWidget {
  const FacultyHomepage({super.key});

  @override
  State<FacultyHomepage> createState() => _FacultyHomepageState();
}

class _FacultyHomepageState extends State<FacultyHomepage> {
  late List<Subject> _resourceSubjects;
  late List<Subject> _managementSubjects;
  String _searchQuery = "";
  final DashboardStatsController statsController = Get.put(
    DashboardStatsController(),
  );
  final AuthService _auth = Get.find<AuthService>();

  static const LinearGradient _topBarGradient = LinearGradient(
    colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();

    // Fetch counts filtered by this faculty's uploads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      statsController.fetchAllCounts(uid: _auth.currentUid);
    });

    _resourceSubjects = [
      Subject(
        title: "Lab Manuals",
        imagePath: "assets/Scard/lab.png",
        gradient: const LinearGradient(
          colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
        ),
        ontap: () {
          Get.to(
            () => AddLabmanualHomepage(
              gradient: LinearGradient(
                colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
              ),
            ),
          );
        },
      ),
      Subject(
        title: "Subject Materials / Notes",
        imagePath: "assets/Scard/sub.png",
        gradient: const LinearGradient(
          colors: [Color.fromARGB(255, 249, 163, 87), Color(0xFFF2C94C)],
        ),
        ontap: () {
          Get.to(
            () => AddSubjectmaterialHomepage(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 249, 163, 87), Color(0xFFF2C94C)],
              ),
            ),
          );
        },
      ),
      Subject(
        title: "Question Papers",
        imagePath: "assets/Scard/question.png",
        gradient: const LinearGradient(
          colors: [Color(0xFFD7CCC8), Color(0xFFBCAAA4)],
        ),
        ontap: () {
          Get.to(
            () => AddQuestionPaperHomePage(
              gradient: LinearGradient(
                colors: [Color(0xFFD7CCC8), Color(0xFFBCAAA4)],
              ),
            ),
          );
        },
      ),
      Subject(
        title: "Circular",
        imagePath: "assets/Scard/circular.png",
        gradient: const LinearGradient(
          colors: [Color(0xFFB3E5FC), Color(0xFF81D4FA)],
        ),
        ontap: () {
          Get.to(
            () => AddCircularHomePage(
              gradient: const LinearGradient(
                colors: [Color(0xFFB3E5FC), Color(0xFF81D4FA)],
              ),
            ),
          );
        },
      ),
      Subject(
        title: "Lost & Find",
        imagePath: "assets/Scard/lost.png",
        gradient: const LinearGradient(
          colors: [Color(0xFFEB5757), Color(0xFFB71C1C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        ontap: () {
          Get.to(
            () => AddLostAndFoundHomePage(
              gradient: const LinearGradient(
                colors: [Color(0xFFEB5757), Color(0xFFB71C1C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          );
        },
      ),
    ];

    _managementSubjects = [
      Subject(
        title: "Create Student",
        imagePath: "assets/Scard/sub.png",
        gradient: const LinearGradient(
          colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
        ),
        ontap: () {
          Get.to(() => const CreateStudentAccountPage());
        },
      ),
      Subject(
        title: "View Student List",
        imagePath: "assets/Scard/sub.png",
        gradient: const LinearGradient(
          colors: [Color(0xFFEF6C00), Color(0xFFFFA726)],
        ),
        ontap: () {
          Get.to(() => const ViewStudentListPage());
        },
      ),
      Subject(
        title: "Resource Management",
        imagePath: "assets/Scard/sub.png",
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
        ),
        ontap: () {
          Get.to(() => const ResourceManagementPage());
        },
      ),
    ];

  }

  void searchSubjects(String query) {
    setState(() => _searchQuery = query.trim().toLowerCase());
  }

  List<Subject> _filterSubjects(List<Subject> subjects) {
    if (_searchQuery.isEmpty) return subjects;
    return subjects.where((s) =>
        s.title.toLowerCase().contains(_searchQuery)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
        flexibleSpace: SizedBox.expand(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: _topBarGradient),
          ),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: "Menu",
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Faculty",
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: MyColors.background),
            ),
            Text(
              "Dashboard",
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: MyColors.background),
            ),
          ],
        ),
        actions: [
          Obx(() {
            final user = _auth.currentUser.value;
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => Get.to(() => const FacultyProfilePage()),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.2),
                    image: user?.profileImageUrl != null
                        ? DecorationImage(
                            image: NetworkImage(user!.profileImageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: user?.profileImageUrl == null
                      ? const Icon(Icons.person, size: 20, color: Colors.white)
                      : null,
                ),
              ),
            );
          }),
        ],
      ),
      drawer: facultyHomePageDrawer(context),

      body: SingleChildScrollView(
        child: Column(
          children: [
            /// Greeting card
            SlideFadeIn(
              delay: const Duration(milliseconds: 40),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Kindly use it with responsibility and care",
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    AppSearchField(
                      hintText: "Search modules",
                      onChanged: searchSubjects,
                    ),
                  ],
                ),
              ),
            ),

            /// Dashboard Stats Section
            SlideFadeIn(
              delay: const Duration(milliseconds: 80),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Obx(() {
                  if (statsController.isLoading.value) {
                    return _buildStatsSkeleton();
                  }
                  return _buildStatsRow(context);
                }),
              ),
            ),

            /// Module Grid — Sectioned
            _buildSection(
              title: "Resource Upload Center",
              subjects: _filterSubjects(_resourceSubjects),
              baseDelay: 60,
            ),
            if (_searchQuery.isEmpty || _filterSubjects(_managementSubjects).isNotEmpty)
              _buildSection(
                title: "Management Tools",
                subjects: _filterSubjects(_managementSubjects),
                baseDelay: 80,
              ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSkeleton() {
    return Row(
      children: List.generate(
        4,
        (i) => Expanded(
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            height: 72,
            decoration: BoxDecoration(
              color: MyColors.surface1,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Subject> subjects,
    required int baseDelay,
  }) {
    if (subjects.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: SlideFadeIn(
            delay: Duration(milliseconds: baseDelay - 20),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: MyColors.textPrimary,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: SlideFadeIn(
            delay: Duration(milliseconds: baseDelay),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.1,
              ),
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                final subject = subjects[index];
                return SubjectCard(
                  title: subject.title,
                  imagePath: subject.imagePath,
                  gradient: subject.gradient,
                  ontap: subject.ontap,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    final stats = [
      _StatData(
        icon: Icons.menu_book,
        label: "Lab Manuals",
        count: statsController.labManualsCount.value,
        gradient: const LinearGradient(
          colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
        ),
        onTap: () {
          Get.to(
            () => AddLabmanualHomepage(
              gradient: LinearGradient(
                colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
              ),
            ),
          );
        },
      ),
      _StatData(
        icon: Icons.auto_stories,
        label: "Materials",
        count: statsController.subjectMaterialsCount.value,
        gradient: const LinearGradient(
          colors: [Color.fromARGB(255, 249, 163, 87), Color(0xFFF2C94C)],
        ),
        onTap: () {
          Get.to(
            () => AddSubjectmaterialHomepage(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 249, 163, 87), Color(0xFFF2C94C)],
              ),
            ),
          );
        },
      ),
      _StatData(
        icon: Icons.description,
        label: "Q. Papers",
        count: statsController.questionPapersCount.value,
        gradient: const LinearGradient(
          colors: [Color(0xFFD7CCC8), Color(0xFFBCAAA4)],
        ),
        onTap: () {
          Get.to(
            () => AddQuestionPaperHomePage(
              gradient: LinearGradient(
                colors: [Color(0xFFD7CCC8), Color(0xFFBCAAA4)],
              ),
            ),
          );
        },
      ),
      _StatData(
        icon: Icons.campaign,
        label: "Circulars",
        count: statsController.circularsCount.value,
        gradient: const LinearGradient(
          colors: [Color(0xFFB3E5FC), Color(0xFF81D4FA)],
        ),
        onTap: () {
          Get.to(
            () => AddCircularHomePage(
              gradient: const LinearGradient(
                colors: [Color(0xFFB3E5FC), Color(0xFF81D4FA)],
              ),
            ),
          );
        },
      ),
    ];

    return Row(
      children: stats.map((s) => Expanded(child: _StatCard(data: s))).toList(),
    );
  }
}

class _StatData {
  final IconData icon;
  final String label;
  final int count;
  final Gradient gradient;
  final VoidCallback onTap;

  _StatData({
    required this.icon,
    required this.label,
    required this.count,
    required this.gradient,
    required this.onTap,
  });
}

class _StatCard extends StatelessWidget {
  final _StatData data;

  const _StatCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: data.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: MyColors.surface1,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: data.gradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(data.icon, size: 16, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  "${data.count}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: MyColors.textPrimary,
                  ),
                ),
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: MyColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
