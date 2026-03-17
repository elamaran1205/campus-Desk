import 'package:academic_project/Faculty_Modules/Add_LabManual/Add_LabManual_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_Lost_and_Found/Add_LostAndFound_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_QustionPaper_Modules/Add_QuestionPaper_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_SubjectMaterial/Add_SubjectMaterial_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_Circular/Add_Circular_HomePage.dart';
import 'package:academic_project/Student_Modules/home_Page_Modules/homePage_drawer.dart';
import 'package:academic_project/Utils/myColors.dart';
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
  late List<Subject> allSubjects;
  late List<Subject> filteredSubjects;

  @override
  void initState() {
    super.initState();

    allSubjects = [
      Subject(
        title: "Lab Manuals",
        subtitle: "Add Programs & Experiments",
        imagePath: "assets/Scard/lab.png",
        info: "Kindly add files in PDF format",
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
        subtitle: "Add Notes & Study Resources",
        imagePath: "assets/Scard/sub.png",
        info: "Kindly add files in PDF format",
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
        subtitle: "Upload any year Question Papers",
        imagePath: "assets/Scard/question.png",
        info: "Upload files in Image or Pdf Formats",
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
        subtitle: "Update College Announcements",
        imagePath: "assets/Scard/circular.png",
        info: "Official Circulars only.Files can be Image or Pdf",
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
        subtitle: "Add a Lost Item",
        imagePath: "assets/Scard/lost.png",
        info: "",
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
        title: Text(
          "Faculy Dashboard",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: MyColors.primary,
          ),
        ),
        centerTitle: true,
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
                  SizedBox(height: 5),
                  Text(
                    "Kindly use it with Responsibility and Care",
                    style: TextStyle(fontSize: 15, color: Colors.grey),
                  ),
                  SizedBox(height: 5),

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
                  childAspectRatio: 0.90,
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
