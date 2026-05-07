import 'dart:async';
import 'package:academic_project/SplashScreen_Modules/user_type.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Faculty_Modules/HomePage_Modules/Faculty_HomePage.dart';
import 'package:academic_project/Student_Modules/home_Page_Modules/Student_HomePage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _show = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _show = true);
    });

    // Initialize AuthService
    Get.put(AuthService(), permanent: true);

    Timer(const Duration(seconds: 4), () async {
      // Check for existing session
      final authService = Get.find<AuthService>();
      if (authService.isLoggedIn.value &&
          authService.currentUser.value != null) {
        final role = authService.currentUser.value!.role;
        if (role == "faculty") {
          Get.offAll(() => const FacultyHomepage());
          return;
        } else if (role == "student") {
          Get.offAll(() => const StudentHomepage());
          return;
        }
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const UserType()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,
      body: Center(
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
          opacity: _show ? 1 : 0,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            offset: _show ? Offset.zero : const Offset(0, 0.05),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.school, size: 80, color: MyColors.primary),
                SizedBox(height: 70),
                SizedBox(width: 150, child: LinearProgressIndicator()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
