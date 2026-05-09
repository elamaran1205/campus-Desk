import 'package:academic_project/Faculty_Modules/Add_SubjectMaterial/addSubject_Controller.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:academic_project/Utils/widgets/year_picker_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddSubjectmaterialHomepage extends StatefulWidget {
  final Gradient gradient;

  const AddSubjectmaterialHomepage({super.key, required this.gradient});

  @override
  State<AddSubjectmaterialHomepage> createState() =>
      _AddSubjectmaterialHomepageState();
}

class _AddSubjectmaterialHomepageState
    extends State<AddSubjectmaterialHomepage> {
  final _formKey = GlobalKey<FormState>();
  final AddSubjectMaterialController controller = Get.put(
    AddSubjectMaterialController(),
  );
  // Controllers
  final TextEditingController staffNameController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController subjectNameController = TextEditingController();
  final TextEditingController refLinkNameController = TextEditingController();
  final TextEditingController refLinkController = TextEditingController();
  final TextEditingController subjectCodeController = TextEditingController();

  String? selectedDepartment;
  String? selectedSemester;

  @override
  void initState() {
    super.initState();
    final auth = Get.find<AuthService>();
    if (auth.currentName != null) {
      staffNameController.text = auth.currentName!;
    }
    if (auth.currentDepartment != null &&
        departments.contains(auth.currentDepartment)) {
      selectedDepartment = auth.currentDepartment;
    }
  }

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

  final List<String> semesters = ["I", "II", "III", "IV", "V", "VI"];

  @override
  void dispose() {
    staffNameController.dispose();
    yearController.dispose();
    subjectNameController.dispose();
    refLinkNameController.dispose();
    refLinkController.dispose();
    subjectCodeController.dispose();
    super.dispose();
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
              SlideFadeIn(
                child: _buildTextField(
                  controller: staffNameController,
                  hint: "Staff Name",
                  icon: Icons.person,
                ),
              ),
              const SizedBox(height: 15),

              SlideFadeIn(
                delay: const Duration(milliseconds: 60),
                child: _buildDropdown(
                  hint: "Department",
                  icon: Icons.apartment,
                  value: selectedDepartment,
                  items: departments,
                  onChanged: (v) => setState(() => selectedDepartment = v),
                ),
              ),
              const SizedBox(height: 20),

              SlideFadeIn(
                delay: const Duration(milliseconds: 90),
                child: _buildDropdown(
                  hint: "Semester (Optional)",
                  icon: Icons.school,
                  value: selectedSemester,
                  items: semesters,
                  onChanged: (v) => setState(() => selectedSemester = v),
                  isRequired: false,
                ),
              ),
              const SizedBox(height: 20),

              SlideFadeIn(
                delay: const Duration(milliseconds: 120),
                child: YearPickerField(controller: yearController),
              ),
              const SizedBox(height: 15),

              SlideFadeIn(
                delay: const Duration(milliseconds: 150),
                child: _buildTextField(
                  controller: subjectNameController,
                  hint: "Subject Name",
                  icon: Icons.menu_book,
                ),
              ),
              const SizedBox(height: 15),
              SlideFadeIn(
                delay: const Duration(milliseconds: 180),
                child: _buildTextField(
                  controller: subjectCodeController,
                  hint: "Subject Code",
                  icon: Icons.format_list_numbered_rounded,
                ),
              ),
              const SizedBox(height: 15),
              SlideFadeIn(
                delay: const Duration(milliseconds: 210),
                child: _gradientCard(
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
              ),

              const SizedBox(height: 20),

              Obx(() {
                final pdfFile = controller.selectedPdf.value;

                return SlideFadeIn(
                  delay: const Duration(milliseconds: 240),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Show PDF name if added
                      if (pdfFile != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.picture_as_pdf,
                                color: Colors.red,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  pdfFile.path.split('/').last,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (pdfFile != null) const SizedBox(height: 10),

                      // Add / Change PDF button
                      OutlinedButton.icon(
                        onPressed: controller.addPdf,
                        icon: const Icon(Icons.picture_as_pdf),
                        label: Text(pdfFile == null ? "Add PDF" : "Change PDF"),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 25),

              Obx(
                () => Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: widget.gradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        controller.uploadSubjectMaterial(
                          staffName: staffNameController.text.trim(),
                          department: selectedDepartment!,
                          semester: selectedSemester,
                          year: yearController.text.trim(),
                          subjectMaterialName: subjectNameController.text
                              .trim(),
                          subjectCode: subjectCodeController.text.trim(),
                          refrenceLinkName: refLinkNameController.text.trim(),
                          referenceLink: refLinkController.text.trim(),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    child: controller.isUploading.value
                        ? LinearProgressIndicator(color: Colors.white)
                        : Text(
                            "Upload",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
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
    bool isRequired = true,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      validator: isRequired
          ? (value) => value == null ? "Required" : null
          : null,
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
