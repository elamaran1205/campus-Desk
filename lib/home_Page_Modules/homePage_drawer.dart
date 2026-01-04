import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';

Drawer homePageDrawer(BuildContext context) {
  return Drawer(
    backgroundColor: MyColors.background,
    child: Column(
      children: [
        // HEADER
        Container(
          padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
          width: double.infinity,
          decoration: BoxDecoration(
            color: MyColors.surface1,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(25),
              bottomRight: Radius.circular(25),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: MyColors.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.school, size: 28, color: MyColors.primary),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "Academic Manual",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Lab Programs & Guides",
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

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

        const Spacer(),

        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            "Version 1.0.0",
            style: TextStyle(fontSize: 12, color: MyColors.textSecondary),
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
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: MyColors.primary.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: MyColors.primary),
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
