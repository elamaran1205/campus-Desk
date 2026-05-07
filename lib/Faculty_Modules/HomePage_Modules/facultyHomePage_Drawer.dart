import 'package:academic_project/Faculty_Modules/Faculty_Profile/faculty_profile_page.dart';
import 'package:academic_project/SplashScreen_Modules/user_type.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Drawer facultyHomePageDrawer(BuildContext context) {
  final authService = Get.find<AuthService>();
  return Drawer(
    backgroundColor: MyColors.background,
    child: Column(
      children: [
        // HEADER
        Container(
          padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(25),
              bottomRight: Radius.circular(25),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.school, size: 28, color: Colors.white),
              ),
              const SizedBox(width: 15),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Campus Desk",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Academic Resources",
                    style: TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        _drawerItem(
          icon: Icons.person_rounded,
          title: "Profile",
          onTap: () {
            Navigator.pop(context);
            Get.to(() => const FacultyProfilePage());
          },
        ),

        _drawerItem(
          icon: Icons.home_rounded,
          title: "Home",
          onTap: () => Navigator.pop(context),
        ),

        _drawerItem(
          icon: Icons.star_rounded,
          title: "Favorites",
          onTap: () {
            Navigator.pop(context);
          },
        ),

        _drawerItem(
          icon: Icons.help_outline_rounded,
          title: "Help",
          onTap: () {
            Navigator.pop(context);
          },
        ),

        _drawerItem(
          icon: Icons.menu_book_rounded,
          title: "User Guide",
          onTap: () {
            Navigator.pop(context);
          },
        ),

        _drawerItem(
          icon: Icons.logout_rounded,
          title: "Logout",
          onTap: () async {
            Navigator.pop(context);
            await authService.logout();
            Get.offAll(() => const UserType());
          },
        ),

        const Spacer(),

        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            "Version 1.0.0",
            style: TextStyle(fontSize: 12, color: Colors.blue.shade300),
          ),
        ),
      ],
    ),
  );
}

Widget _drawerItem({
  required IconData icon,
  required String title,
  required VoidCallback onTap,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2A5298).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF1E3C72)),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    ),
  );
}
