import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';

class MtProg5Output extends StatelessWidget {
  final Gradient gradient;
  const MtProg5Output({super.key, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: MyColors.background, appBar: AppBar());
  }
}
