import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/code_Block_widget.dart';
import 'package:academic_project/Utils/widgets/output_Button_widget.dart';
import 'package:academic_project/Utils/widgets/programInfo_widget.dart';
import 'package:flutter/material.dart';

class PyProg3 extends StatelessWidget {
  final Gradient gradient;

  const PyProg3({super.key, required this.gradient});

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
          "Program 1",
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
            content: "To check whether a number is even or odd..",
          ),
          InfoSection(
            title: 'PROCEDURE',
            content: '''
1. Read a number.
2. Use modulus operator %.
3. Check remainder.''',
          ),
          CodeSection(
            title: 'oddOrEven.py',
            code: '''
n = int(input("Enter a number: "))
if n % 2 == 0:
    print("Even")
else:
    print("Odd")
''',
          ),
          OutputButtonWidget(
            gradient: gradient,
            onRunTap: () {},
            outputText: '''
          Enter a number: 7
          Odd''',
          ),
        ],
      ),
    );
  }
}
