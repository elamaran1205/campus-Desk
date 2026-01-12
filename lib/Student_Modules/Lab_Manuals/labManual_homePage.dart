import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';

class LabmanualHomepage extends StatefulWidget {
  final Gradient gradient;
  const LabmanualHomepage({super.key, required this.gradient});

  @override
  State<LabmanualHomepage> createState() => _LabmanualHomepageState();
}

class _LabmanualHomepageState extends State<LabmanualHomepage> {
  String selectedSemester = "All";
  String selectedDepartment = "All";

  final List<String> semesters = [
    "All",
    "Sem 1",
    "Sem 2",
    "Sem 3",
    "Sem 4",
    "Sem 5",
    "Sem 6",
  ];

  final List<String> departments = [
    "All",
    "BCA",
    "BSc CS",
    "BCom",
    "BA English",
    "BA Tamil",
  ];

  final List<Map<String, String>> subjects = [
    {
      "name": "DSC III - Python Programming Lab Manual",
      "department": "BCA",
      "semester": "Sem 3",
      "year": "2024",
    },
    {
      "name": "Data Structures Lab Manual",
      "department": "BSc CS",
      "semester": "Sem 4",
      "year": "2024",
    },
    {
      "name": "Operating Systems Lab Manual",
      "department": "BCA",
      "semester": "Sem 5",
      "year": "2024",
    },
    {
      "name": "Java Programming Lab Manual",
      "department": "BCom",
      "semester": "Sem 3",
      "year": "2023",
    },
    {
      "name": "Web Development Lab Manual",
      "department": "BCA",
      "semester": "Sem 6",
      "year": "2024",
    },
    {
      "name": "Web Designing Lab Manual",
      "department": "B.com",
      "semester": "Sem 4",
      "year": "2014",
    },
    {
      "name": "C Lab Manual",
      "department": "Bsc",
      "semester": "Sem 5",
      "year": "2024",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: widget.gradient),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
          color: MyColors.background,
        ),
        title: Text(
          "Subject Materials",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: MyColors.background,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 Search bar
            TextField(
              decoration: InputDecoration(
                hintText: "Search Lab manuals",
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 🎓 Filters
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedSemester,
                    items: semesters
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedSemester = value!;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: "Semester",
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedDepartment,
                    items: departments
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDepartment = value!;
                      });
                    },
                    decoration: InputDecoration(
                      labelText: "Department",
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // lab manuals
            Expanded(
              child: ListView.builder(
                itemCount: subjects.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: MyColors.surface1,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        // Navigate to materials list
                      },
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 🔹 Icon bubble
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: widget.gradient.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: ShaderMask(
                              shaderCallback: (bounds) {
                                return widget.gradient.createShader(bounds);
                              },
                              child: const Icon(
                                Icons.menu_book,
                                size: 22,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          const SizedBox(width: 14),

                          // 🔹 Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Subject name
                                Text(
                                  subjects[index]["name"]!,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                // Meta info row
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    _MetaChip(
                                      label: subjects[index]["department"]!,
                                    ),
                                    _MetaChip(
                                      label: subjects[index]["semester"]!,
                                    ),
                                    _MetaChip(label: subjects[index]["year"]!),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 8),

                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 14,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  const _MetaChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: Colors.black54,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
