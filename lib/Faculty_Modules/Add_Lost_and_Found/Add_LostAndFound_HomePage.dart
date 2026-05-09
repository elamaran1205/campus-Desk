import 'package:academic_project/Faculty_Modules/Add_Lost_and_Found/Add_LostAndFound_Controller.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddLostAndFoundHomePage extends StatefulWidget {
  final Gradient gradient;

  const AddLostAndFoundHomePage({super.key, required this.gradient});

  @override
  State<AddLostAndFoundHomePage> createState() =>
      _AddLostAndFoundHomePageState();
}

class _AddLostAndFoundHomePageState extends State<AddLostAndFoundHomePage> {
  final _formKey = GlobalKey<FormState>();
  final AddLostAndFoundController controller = Get.put(
    AddLostAndFoundController(),
  );

  final TextEditingController staffNameController = TextEditingController();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController reportCentreController = TextEditingController();

  String selectedStatus = "Lost";

  @override
  void initState() {
    super.initState();
    final auth = Get.find<AuthService>();
    if (auth.currentName != null) {
      staffNameController.text = auth.currentName!;
    }
  }

  @override
  void dispose() {
    staffNameController.dispose();
    titleController.dispose();
    descriptionController.dispose();
    reportCentreController.dispose();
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
          "Lost & Found",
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
                  hint: "Title",
                  icon: Icons.title,
                ),
              ),
              const SizedBox(height: 15),
              SlideFadeIn(
                delay: const Duration(milliseconds: 60),
                child: _buildStatusSelector(),
              ),
              const SizedBox(height: 15),
              SlideFadeIn(
                delay: const Duration(milliseconds: 90),
                child: _buildTextField(
                  controller: reportCentreController,
                  hint: "Report Centre",
                  icon: Icons.location_on,
                ),
              ),
              const SizedBox(height: 15),
              SlideFadeIn(
                delay: const Duration(milliseconds: 120),
                child: _buildTextField(
                  controller: descriptionController,
                  hint: "Description",
                  icon: Icons.description,
                  maxLines: 3,
                ),
              ),
              const SizedBox(height: 20),
              Obx(() {
                final file = controller.selectedImage.value;
                return SlideFadeIn(
                  delay: const Duration(milliseconds: 150),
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
                          child: Image.file(
                            file,
                            height: 160,
                            fit: BoxFit.cover,
                          ),
                        ),
                      if (file != null) const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: controller.addImage,
                        icon: const Icon(Icons.image),
                        label: Text(
                          file == null ? "Add Image" : "Change Image",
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
                              controller.uploadLostAndFound(
                                title: titleController.text.trim(),
                                staffName: staffNameController.text.trim(),
                                description: descriptionController.text.trim(),
                                reportCentre: reportCentreController.text
                                    .trim(),
                                status: selectedStatus,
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
                            "Post Lost & Found",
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

  Widget _buildStatusSelector() {
    const statuses = ["Lost", "Found"];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: const Text(
            "Status",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ),
        Row(
          children: statuses.map((status) {
            final isSelected = selectedStatus == status;
            final Color chipColor = status == "Lost"
                ? const Color(0xFFE65100)
                : const Color(0xFF2E7D32);
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: status == "Lost" ? 0 : 6,
                  right: status == "Found" ? 0 : 6,
                ),
                child: GestureDetector(
                  onTap: () => setState(() => selectedStatus = status),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? chipColor.withValues(alpha: 0.12)
                          : MyColors.surface1,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? chipColor : Colors.grey.shade300,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isSelected)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Icon(
                              Icons.check_circle,
                              size: 16,
                              color: chipColor,
                            ),
                          ),
                        Text(
                          status,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? chipColor : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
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
}
