import 'package:academic_project/Faculty_Modules/Add_SubjectMaterial/addSubject_Controller.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddSubjectMaterialHomePage extends StatefulWidget {
  final Gradient gradient;

  const AddSubjectMaterialHomePage({super.key, required this.gradient});

  @override
  State<AddSubjectMaterialHomePage> createState() =>
      _AddSubjectMaterialHomePageState();
}

class _AddSubjectMaterialHomePageState
    extends State<AddSubjectMaterialHomePage> {
  final _formKey = GlobalKey<FormState>();
  final AddSubjectMaterialController controller = Get.put(
    AddSubjectMaterialController(),
  );
  // Controllers
  final TextEditingController staffNameController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController labManualController = TextEditingController();
  final TextEditingController refLinkNameController = TextEditingController();
  final TextEditingController refLinkController = TextEditingController();

  String? selectedDepartment;
  String? selectedSemester;

  final List<String> departments = [
    "Tamil",
    "English",
    "History",
    "Economics",
    "Commerce",
    "Business Administration",
    "Mathematics",
    "Physics",
    "Chemistry",
    "Computer Science",
    "Computer Applications",
    "BBA",
    "BCom",
  ];

  final List<String> semesters = [
    "I",
    "II",
    "III",
    "IV",
    "V",
    "VI",
    "VII",
    "VIII",
  ];

  @override
  void dispose() {
    staffNameController.dispose();
    yearController.dispose();
    labManualController.dispose();
    refLinkNameController.dispose();
    refLinkController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final data = {
        "staffName": staffNameController.text.trim(),
        "department": selectedDepartment,
        "semester": selectedSemester,
        "year": yearController.text.trim(),
        "labManualName": labManualController.text.trim(),
        "referenceName": refLinkNameController.text.trim(),
        "referenceLink": refLinkController.text.trim(),
      };

      debugPrint("FORM DATA → $data");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Lab Manual Submitted")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: widget.gradient),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Add Subject Material",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(
                controller: staffNameController,
                hint: "Staff Name",
                icon: Icons.person,
              ),
              const SizedBox(height: 15),

              _buildDropdown(
                hint: "Department",
                icon: Icons.apartment,
                value: selectedDepartment,
                items: departments,
                onChanged: (v) => setState(() => selectedDepartment = v),
              ),
              const SizedBox(height: 20),

              _buildDropdown(
                hint: "Semester",
                icon: Icons.school,
                value: selectedSemester,
                items: semesters,
                onChanged: (v) => setState(() => selectedSemester = v),
              ),
              const SizedBox(height: 20),

              _buildTextField(
                controller: yearController,
                hint: "Year",
                icon: Icons.calendar_today,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 15),

              _buildTextField(
                controller: labManualController,
                hint: "Subject Name",
                icon: Icons.menu_book,
              ),
              const SizedBox(height: 15),

              _gradientCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Optional",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),

                    _buildTextField(
                      controller: refLinkNameController,
                      hint: "Reference Link Name",
                      icon: Icons.text_fields,
                      isRequired: false,
                    ),
                    const SizedBox(height: 15),

                    _buildTextField(
                      controller: refLinkController,
                      hint: "Reference Link",
                      icon: Icons.link,
                      isRequired: false,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Obx(
                () => Column(
                  children: [
                    OutlinedButton.icon(
                      onPressed: controller.addPdf,
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text("Add PDF"),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),

                    const SizedBox(height: 10),

                    if (controller.pdfFiles.isNotEmpty)
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.pdfFiles.length,
                        itemBuilder: (context, index) {
                          return Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.picture_as_pdf,
                                color: Colors.red,
                              ),
                              title: Text(
                                controller.pdfNames[index],
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.red,
                                ),
                                onPressed: () => controller.removePdf(index),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  ),
                  child: const Text(
                    "Upload",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔧 TextField
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = true,
  }) {
    return TextFormField(
      onTapOutside: (PointerDownEvent event) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      controller: controller,
      keyboardType: keyboardType,
      validator: (value) {
        if (isRequired && (value == null || value.trim().isEmpty)) {
          return "Required";
        }
        return null;
      },
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: hint,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // 🔧 Dropdown
  Widget _buildDropdown({
    required String hint,
    required IconData icon,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      validator: (value) => value == null ? "Required" : null,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: hint,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: onChanged,
    );
  }

  // 🎨 Card
  Widget _gradientCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: MyColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(12),
      child: child,
    );
  }
}
