import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';

class LostAndFoundPage extends StatelessWidget {
  final Gradient gradient;

  const LostAndFoundPage({super.key, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: gradient)),
        title: const Text(
          "Lost & Found",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: MyColors.background,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _LostFoundCard(
              gradient: gradient,
              type: "Lost",
              itemName: "Sonata Watch",
              description:
                  "Black colour watch with a blue mark on the backside panel.",
            ),
            _LostFoundCard(
              gradient: gradient,
              type: "Found",
              itemName: "College ID Card",
              description: "Found near library entrance. Name: Arun Kumar.",
            ),
            _LostFoundCard(
              gradient: gradient,
              type: "Lost",
              itemName: "Black Backpack",
              description:
                  "Medium size backpack with laptop inside. Lost near canteen.",
            ),
          ],
        ),
      ),
    );
  }
}

class _LostFoundCard extends StatelessWidget {
  final Gradient gradient;
  final String type;
  final String itemName;
  final String description;

  const _LostFoundCard({
    required this.gradient,
    required this.type,
    required this.itemName,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLost = type == "Lost";

    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      decoration: BoxDecoration(
        color: MyColors.surface1,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Header (like Insta)
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isLost ? Icons.report_problem : Icons.check_circle,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    itemName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isLost
                        ? Colors.red.withOpacity(0.15)
                        : Colors.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    type,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isLost ? Colors.red : Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 🔹 Big image area (Insta-style)
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(gradient: gradient.withOpacity(0.18)),
            child: const Center(
              child: Icon(Icons.image, size: 60, color: Colors.white70),
            ),
          ),

          // 🔹 Description + reporting info
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),

                const SizedBox(height: 14),

                // 📍 Reporting area
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Icon(Icons.location_on, size: 18, color: Colors.grey),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Reporting Area:\nBCA Department, A Block, Third Floor",
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
