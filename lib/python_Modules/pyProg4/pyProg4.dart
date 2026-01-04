import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/code_Block_widget.dart';
import 'package:academic_project/Utils/widgets/output_Button_widget.dart';
import 'package:academic_project/Utils/widgets/programInfo_widget.dart';
import 'package:flutter/material.dart';

class PyProg4 extends StatelessWidget {
  final Gradient gradient;

  const PyProg4({super.key, required this.gradient});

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
          "Program 4",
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
            content: "To find the largest of two numbers.",
          ),
          InfoSection(
            title: 'PROCEDURE',
            content: '''
1. Read two numbers.
2. Compare using if-else.
3. Print the larger value.''',
          ),
          CodeSection(
            title: 'condition.py',
            code: '''
a = int(input("Enter first number: "))
b = int(input("Enter second number: "))

if a > b:
    print(a)
else:
    print(b)
''',
          ),
          OutputButtonWidget(
            gradient: gradient,
            onRunTap: () {},
            outputText: '''
Enter first number: 10
Enter second number: 5
10''',
          ),
        ],
      ),
    );
  }
}
