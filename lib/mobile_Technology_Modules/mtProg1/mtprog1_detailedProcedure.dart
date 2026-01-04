import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/procedure_Step_widget.dart';
import 'package:flutter/material.dart';

class Mtprog1Detailedprocedure extends StatelessWidget {
  final Gradient gradient;

  const Mtprog1Detailedprocedure({super.key, required this.gradient});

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
        title: Expanded(
          child: Text(
            "Detailed Procedure",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: MyColors.background,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ProcedureStep(
            stepNumber: 1,
            title: "Create a New Android Project",
            imagePath: "assets/procedure/step1.png",
          ),
          ProcedureStep(
            stepNumber: 2,
            title: "Design UI using XML Layout",
            imagePath: "assets/procedure/step2.png",
          ),
          ProcedureStep(
            stepNumber: 3,
            title: "Write Java Code",
            imagePath: "assets/procedure/step3.png",
          ),
          ProcedureStep(
            stepNumber: 4,
            title: "Run the Application",
            imagePath: "assets/procedure/step4.png",
          ),
        ],
      ),
    );
  }
}
