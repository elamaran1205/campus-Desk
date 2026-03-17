import 'package:academic_project/Faculty_Modules/Add_LabManual/Add_LabManual_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_Lost_and_Found/Add_LostAndFound_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_QustionPaper_Modules/Add_QuestionPaper_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_SubjectMaterial/Add_SubjectMaterial_HomePage.dart';
import 'package:academic_project/Faculty_Modules/Add_Circular/Add_Circular_HomePage.dart';
import 'package:academic_project/Faculty_Modules/HomePage_Modules/facultyHomePage_Drawer.dart';
import 'package:academic_project/Student_Modules/home_Page_Modules/homePage_drawer.dart';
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
  late List<Subject> allSubjects;
  late List<Subject> filteredSubjects;

  static const LinearGradient _topBarGradient = LinearGradient(
    colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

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
                margin: const EdgeInsets.all(16),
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
                  return SlideFadeIn(
                    delay: Duration(milliseconds: 60 + (index * 35)),
                    child: SubjectCard(
                      title: subject.title,
                      subtitle: subject.subtitle,
                      imagePath: subject.imagePath,
                      gradient: subject.gradient,
                      ontap: subject.ontap,
                    ),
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
