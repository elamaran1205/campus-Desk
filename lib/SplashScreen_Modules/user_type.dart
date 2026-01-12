import 'package:academic_project/Faculty_Modules/HomePage_Modules/Faculty_HomePage.dart';
import 'package:academic_project/Student_Modules/home_Page_Modules/Student_HomePage.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserType extends StatefulWidget {
  const UserType({super.key});

  @override
  State<UserType> createState() => _UserTypeState();
}

class _UserTypeState extends State<UserType> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 40),
            Icon(Icons.school, size: 80, color: MyColors.primary),
            Text(
              "Campus Desk",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: MyColors.primary,
              ),
            ),
            SizedBox(height: 100),
            Text(
              "Select who you are",
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),

            SizedBox(height: 10),

            InkWell(
              onTap: () {
                Get.to(() => FacultyHomepage());
              },
              child: Container(
                height: 50,
                width: 270,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: MyColors.primary,
                ),
                child: Center(
                  child: Text(
                    "Faculty",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),

            InkWell(
              onTap: () {
                Get.to(() => StudentHomepage());
              },
              child: Container(
                height: 50,
                width: 270,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: MyColors.background,
                  border: Border.all(color: MyColors.primary),
                ),
                child: Center(
                  child: Text(
                    "Student",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: MyColors.primary,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
