import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/python_Modules/pyProg1/pyProg1.dart';
import 'package:academic_project/python_Modules/pyProg2/pyProg2.dart';
import 'package:academic_project/python_Modules/pyProg3/pyProg3.dart';
import 'package:academic_project/python_Modules/pyProg4/pyProg4.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PythonProgramList extends StatelessWidget {
  final String subjectName;
  final Gradient gradient;

  const PythonProgramList({
    super.key,
    required this.subjectName,
    required this.gradient,
  });
  static const List<String> pythonProgramList = [
    "Hello World",
    "Add Two Numbers",
    "Check Even or Odd",
    "Find Largest of Two Numbers",
    "Swap Two Numbers",
    "Create an App to display Home screen Widge",
    "Create a chat Application",
    "Create simple Camera application",
    "Create basic list view Demo",
    "Create a Simple Web Browser",
    "Create a simple Location Finder Application",
    "Create a simple alarm clock",
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: gradient)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
          color: MyColors.background,
        ),
        title: Text(
          subjectName,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: MyColors.background,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          programTile(0, "1", () {
            Get.to(() => PyProg1(gradient: gradient));
          }),
          programTile(1, "2", () {
            Get.to(() => PyProg2(gradient: gradient));
          }),
          programTile(2, "3", () {
            Get.to(() => PyProg3(gradient: gradient));
          }),
          programTile(3, "4", () {
            Get.to(() => PyProg4(gradient: gradient));
          }),
        ],
      ),
    );
  }

  InkWell programTile(int index, String ind, VoidCallback ontap) {
    return InkWell(
      onTap: ontap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: MyColors.surface1,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(
              ind,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                pythonProgramList[index],
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
