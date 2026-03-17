import 'package:academic_project/SplashScreen_Modules/splash_Screen.dart';
import 'package:academic_project/Utils/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 260),
      home: const SplashScreen(),
    );
  }
}
