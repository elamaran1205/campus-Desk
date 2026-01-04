import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/code_Block_widget.dart';
import 'package:academic_project/Utils/widgets/output_Button_widget.dart';
import 'package:academic_project/Utils/widgets/programInfo_widget.dart';
import 'package:flutter/material.dart';

class PyProg1 extends StatelessWidget {
  final Gradient gradient;

  const PyProg1({super.key, required this.gradient});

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
            content: "To display a simple message using Python.",
          ),
          InfoSection(
            title: 'PROCEDURE',
            content: '''
Use the print() function.
Pass the message as a string.''',
          ),
          CodeSection(
            title: 'hello.py',
            code: '''
print("Hello, World!")
''',
          ),
          OutputButtonWidget(
            gradient: gradient,
            onRunTap: () {},
            outputText: 'Hello, World!',
          ),
        ],
      ),
    );
  }
}
