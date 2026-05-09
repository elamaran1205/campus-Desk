import 'package:academic_project/Faculty_Modules/Add_Circular/Add_Circular_Controller.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:academic_project/Utils/widgets/year_picker_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddCircularHomePage extends StatefulWidget {
  final Gradient gradient;

  const AddCircularHomePage({super.key, required this.gradient});

  @override
  State<AddCircularHomePage> createState() => _AddCircularHomePageState();
}

class _AddCircularHomePageState extends State<AddCircularHomePage> {
  final _formKey = GlobalKey<FormState>();
  final AddCircularController controller = Get.put(AddCircularController());

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController staffNameController = TextEditingController();

  String? selectedDepartment;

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
    "General",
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

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    yearController.dispose();
    staffNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: widget.gradient),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Add Circular",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
                delay: const Duration(milliseconds: 30),
                child: _buildTextField(
                  controller: titleController,
                  hint: "Circular Title",
                  icon: Icons.title,
                ),
              ),
              const SizedBox(height: 15),
              SlideFadeIn(
                delay: const Duration(milliseconds: 60),
                child: _buildTextField(
                  controller: descriptionController,
                  hint: "Description",
                  icon: Icons.description,
                  maxLines: 3,
                ),
              ),
              const SizedBox(height: 15),
              SlideFadeIn(
                delay: const Duration(milliseconds: 90),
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
                delay: const Duration(milliseconds: 120),
                child: YearPickerField(
                  controller: yearController,
                ),
              ),
              const SizedBox(height: 20),
              Obx(() {
                final file = controller.selectedFile.value;

                return SlideFadeIn(
                  delay: const Duration(milliseconds: 180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (file != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child:
                              file.path.endsWith(".jpg") ||
                                  file.path.endsWith(".png") ||
                                  file.path.endsWith(".jpeg")
                              ? Image.file(file, height: 120, fit: BoxFit.cover)
                              : Row(
                                  children: [
                                    const Icon(
                                      Icons.picture_as_pdf,
                                      color: Colors.red,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        file.path.split('/').last,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      if (file != null) const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: controller.addFile,
                        icon: const Icon(Icons.attach_file),
                        label: Text(
                          file == null ? "Add Image or PDF" : "Change File",
                        ),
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
                    onPressed: controller.isUploading.value
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              controller.uploadCircular(
                                staffName: staffNameController.text.trim(),
                                title: titleController.text.trim(),
                                description: descriptionController.text.trim(),
                                department: selectedDepartment ?? "General",
                                year: yearController.text.trim(),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    child: controller.isUploading.value
                        ? const LinearProgressIndicator()
                        : const Text(
                            "Upload Circular",
                            style: TextStyle(fontSize: 16, color: Colors.white),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = true,
    int maxLines = 1,
  }) {
    return TextFormField(
      onTapOutside: (PointerDownEvent event) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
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

  Widget _buildDropdown({
    required String hint,
    required IconData icon,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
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
}
