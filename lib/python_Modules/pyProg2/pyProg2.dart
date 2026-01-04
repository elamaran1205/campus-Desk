import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/code_Block_widget.dart';
import 'package:academic_project/Utils/widgets/output_Button_widget.dart';
import 'package:academic_project/Utils/widgets/programInfo_widget.dart';
import 'package:flutter/material.dart';

class PyProg2 extends StatelessWidget {
  final Gradient gradient;

  const PyProg2({super.key, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          "Program 2",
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
          InfoSection(
            title: 'AIM',
            content: "To add two numbers entered by the user.",
          ),
          InfoSection(
            title: 'PROCEDURE',
            content: '''
1. Read two numbers using input().
2. Convert them to integers.
3. Add and display the result.''',
          ),
          CodeSection(
            title: 'sum.py',
            code: '''
a = int(input("Enter first number: "))
b = int(input("Enter second number: "))
print(a + b)''',
          ),
          OutputButtonWidget(
            gradient: gradient,
            onRunTap: () {},
            outputText: '''
Enter first number: 5
Enter second number: 3
8''',
          ),
        ],
      ),
    );
  }
}
