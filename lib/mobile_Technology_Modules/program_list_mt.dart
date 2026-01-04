import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/mobile_Technology_Modules/mtProg1/mt_prog1.dart';
import 'package:academic_project/mobile_Technology_Modules/mtProg2/mt_prog2.dart';
import 'package:academic_project/mobile_Technology_Modules/mtProg3/mtProg3.dart';
import 'package:academic_project/mobile_Technology_Modules/mtProg4/mtProg4.dart';
import 'package:academic_project/mobile_Technology_Modules/mtProg5/mtprog5.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MtProgramListPage extends StatelessWidget {
  final String subjectName;
  final Gradient gradient;

  const MtProgramListPage({
    super.key,
    required this.subjectName,
    required this.gradient,
  });
  static const List<String> mobileTechnologyPrograms = [
    "Program to Create an App to display “Hello World”",
    "Create an app to perform Arithmetic operation",
    "Create an App to open multiple options",
    "Create an app to Pickup orders",
    "Create an App for a calculator",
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
            Get.to(
              () => MtProg1(
                programTitle: mobileTechnologyPrograms[0],
                gradient: gradient,
              ),
            );
          }),
          programTile(1, "2", () {
            Get.to(() => MtProg2(gradient: gradient));
          }),
          programTile(2, "3", () {
            Get.to(() => MtProg3(gradient: gradient));
          }),
          programTile(3, "4", () {
            Get.to(() => MtProg4(gradient: gradient));
          }),
          programTile(4, "5", () {
            Get.to(() => MtProg5(gradient: gradient));
          }),
          // programTile(),
          // programTile(),
          // programTile(),
          // programTile(),
          // programTile(),
          // programTile(),
          // programTile(),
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
                mobileTechnologyPrograms[index],
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
