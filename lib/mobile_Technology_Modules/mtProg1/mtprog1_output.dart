import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';

class Mtprog1Output extends StatelessWidget {
  const Mtprog1Output({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,
      body: Center(child: Text("Hello World", style: TextStyle(fontSize: 20))),
    );
  }
}
