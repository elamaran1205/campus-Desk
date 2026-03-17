import 'package:academic_project/Student_Modules/Lab_Manuals/labManual_homePage.dart';
import 'package:academic_project/Student_Modules/Lost_and_Found/lost_and_found_homePage.dart';
import 'package:academic_project/Student_Modules/Question_Papers/QuestionPaper_homePage.dart';
import 'package:academic_project/Student_Modules/Subject_Materials/subjectMaterial_homePage.dart';
import 'package:academic_project/Student_Modules/Circulars/Circulars_homePage.dart';
import 'package:academic_project/Student_Modules/home_Page_Modules/homePage_drawer.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Student_Modules/home_Page_Modules/Subject_model.dart';
import 'package:academic_project/Student_Modules/home_Page_Modules/subject_Container.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StudentHomepage extends StatefulWidget {
  const StudentHomepage({super.key});

  @override
  State<StudentHomepage> createState() => _StudentHomepageState();
}

class _StudentHomepageState extends State<StudentHomepage> {
  late List<Subject> allSubjects;
  late List<Subject> filteredSubjects;

  @override
  void initState() {
    super.initState();

    allSubjects = [
      Subject(
        title: "Lab Manuals",
        subtitle: "Programs & Experiments",
        imagePath: "assets/Scard/lab.png",
        info: "All lab programs with code",
        gradient: const LinearGradient(
          colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
        ),
        ontap: () {
          Get.to(
            () => LabmanualHomepage(
              gradient: LinearGradient(
                colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
              ),
            ),
          );
        },
      ),
      Subject(
        title: "Subject Materials / Notes",
        subtitle: "Notes & Study Resources",
        imagePath: "assets/Scard/sub.png",
        info: "PDF notes for all subjects",
        gradient: const LinearGradient(
          colors: [Color.fromARGB(255, 249, 163, 87), Color(0xFFF2C94C)],
        ),
        ontap: () {
          Get.to(
            () => SubjectMaterialHomePage(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 249, 163, 87), Color(0xFFF2C94C)],
              ),
            ),
          );
        },
      ),
      Subject(
        title: "Question Papers",
        subtitle: "Previous Year Papers",
        imagePath: "assets/Scard/question.png",
        info: "",
        gradient: const LinearGradient(
          colors: [Color(0xFFD7CCC8), Color(0xFFBCAAA4)],
        ),
        ontap: () {
          Get.to(
            () => QuestionPaperHomePage(
              gradient: const LinearGradient(
                colors: [Color(0xFFD7CCC8), Color(0xFFBCAAA4)],
              ),
            ),
          );
        },
      ),
      Subject(
        title: "Circular",
        subtitle: "College Announcements",
        imagePath: "assets/Scard/circular.png",
        info: "Official Circulars",
        gradient: const LinearGradient(
          colors: [Color(0xFFB3E5FC), Color(0xFF81D4FA)],
        ),
        ontap: () {
          Get.to(
            () => CircularsHomePage(
              gradient: const LinearGradient(
                colors: [Color(0xFFB3E5FC), Color(0xFF81D4FA)],
              ),
            ),
          );
        },
      ),
      Subject(
        title: "Lost & Find",
        subtitle: "Find your lost items inside campus",
        imagePath: "assets/Scard/lost.png",
        info: "Official updates & notices",
        gradient: const LinearGradient(
          colors: [Color(0xFFEB5757), Color(0xFFB71C1C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        ontap: () {
          Get.to(
            () => LostAndFoundPage(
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

    // initially show all subjects
    filteredSubjects = List.from(allSubjects);
  }

  void searchSubjects(String query) {
    setState(() {
      filteredSubjects = allSubjects
          .where(
            (subject) =>
                subject.title.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,

      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: MyColors.background,
      ),
      drawer: homePageDrawer(context),
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// Greeting card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: MyColors.surface1,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Hello,", style: TextStyle(fontSize: 15)),
                  Text(
                    "Dear Student 👋",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: MyColors.primary,
                    ),
                  ),
                  SizedBox(height: 10),

                  /// Search bar
                  TextField(
                    onChanged: searchSubjects,
                    onTapOutside: (PointerDownEvent event) {
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                    decoration: InputDecoration(
                      hintText: "Search subjects",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 20,
                  childAspectRatio: 0.80,
                ),
                itemCount: filteredSubjects.length,
                itemBuilder: (context, index) {
                  final subject = filteredSubjects[index];
                  return SubjectCard(
                    title: subject.title,
                    subtitle: subject.subtitle,
                    imagePath: subject.imagePath,
                    gradient: subject.gradient,

                    ontap: subject.ontap,
                  );
                },
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
