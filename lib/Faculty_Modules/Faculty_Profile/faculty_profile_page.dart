import 'dart:io';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/user_model.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FacultyProfilePage extends StatefulWidget {
  const FacultyProfilePage({super.key});

  @override
  State<FacultyProfilePage> createState() => _FacultyProfilePageState();
}

class _FacultyProfilePageState extends State<FacultyProfilePage> {
  final AuthService _auth = Get.find<AuthService>();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;

  String? _selectedDepartment;
  String? _selectedDesignation;
  File? _selectedImage;
  bool _isUploading = false;
  bool _isSaving = false;

  static const List<String> _departments = [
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

  static const List<String> _designations = [
    "Professor",
    "Associate Professor",
    "Assistant Professor",
    "Lecturer",
    "Senior Lecturer",
    "HOD",
  ];

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser.value;
    _nameController = TextEditingController(text: user?.name ?? "");
    _phoneController = TextEditingController(text: user?.phoneNumber ?? "");
    _emailController = TextEditingController(text: user?.email ?? "");
    _syncDropdownsFromUser(user);
  }

  /// Returns null if [value] is null, empty, or not in [items] — prevents
  /// DropdownButton assertion crashes from invalid initial values.
  String? _safeDropdownValue(String? value, List<String> items) {
    if (value == null || value.isEmpty) return null;
    return items.contains(value) ? value : null;
  }

  /// Refresh dropdown state from the current UserModel.
  void _syncDropdownsFromUser(UserModel? user) {
    setState(() {
      _selectedDepartment = _safeDropdownValue(user?.department, _departments);
      _selectedDesignation = _safeDropdownValue(user?.designation, _designations);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result != null && result.files.single.path != null) {
      setState(() => _selectedImage = File(result.files.single.path!));
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);

    String? imageUrl;

    // Upload image first if selected
    if (_selectedImage != null) {
      setState(() => _isUploading = true);
      final uploadResult = await _auth.uploadProfileImage(
        imageFile: _selectedImage!,
      );
      setState(() => _isUploading = false);

      if (!uploadResult.success) {
        Get.snackbar(
          "Upload Failed",
          uploadResult.error ?? "Could not upload image",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFB71C1C),
          colorText: Colors.white,
        );
        setState(() => _isSaving = false);
        return;
      }
      imageUrl = uploadResult.url;
    }

    final result = await _auth.updateProfile(
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      department: _selectedDepartment,
      designation: _selectedDesignation,
      profileImageUrl: imageUrl,
    );

    setState(() => _isSaving = false);

    if (result.success) {
      Get.snackbar(
        "Success",
        "Profile updated successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF2E7D32),
        colorText: Colors.white,
      );
      _syncDropdownsFromUser(_auth.currentUser.value);
      setState(() => _selectedImage = null);
    } else {
      Get.snackbar(
        "Error",
        result.error ?? "Failed to update profile",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFB71C1C),
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradient = const LinearGradient(
      colors: [Color(0xFF283593), Color(0xFF5C6BC0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: gradient)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "My Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        final user = _auth.currentUser.value;
        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Profile image section
                SlideFadeIn(
                  delay: const Duration(milliseconds: 40),
                  child: GestureDetector(
                    onTap: _isSaving ? null : _pickImage,
                    child: Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: MyColors.surface1,
                            border: Border.all(
                              color: const Color(0xFF283593).withValues(alpha: 0.3),
                              width: 3,
                            ),
                            image: _selectedImage != null
                                ? DecorationImage(
                                    image: FileImage(_selectedImage!),
                                    fit: BoxFit.cover,
                                  )
                                : (user.profileImageUrl != null
                                    ? DecorationImage(
                                        image: NetworkImage(user.profileImageUrl!),
                                        fit: BoxFit.cover,
                                      )
                                    : null),
                          ),
                          child: (_selectedImage == null &&
                                  user.profileImageUrl == null)
                              ? const Icon(
                                  Icons.person,
                                  size: 50,
                                  color: MyColors.textSecondary,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF283593),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: MyColors.background,
                                width: 2,
                              ),
                            ),
                            child: _isUploading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.camera_alt,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Tap to change photo",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey.shade400,
                  ),
                ),
                const SizedBox(height: 24),

                // Read-only Email
                SlideFadeIn(
                  delay: const Duration(milliseconds: 60),
                  child: TextFormField(
                    controller: _emailController,
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: "Email",
                      prefixIcon: const Icon(Icons.email_outlined),
                      filled: true,
                      fillColor: MyColors.surface1,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Editable fields
                SlideFadeIn(
                  delay: const Duration(milliseconds: 80),
                  child: TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: "Full Name",
                      prefixIcon: const Icon(Icons.person),
                      filled: true,
                      fillColor: MyColors.surface1,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Required";
                      if (v.trim().length < 2) return "Enter a valid name";
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),

                SlideFadeIn(
                  delay: const Duration(milliseconds: 100),
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: "Phone Number",
                      prefixIcon: const Icon(Icons.phone),
                      filled: true,
                      fillColor: MyColors.surface1,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Required";
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),

                SlideFadeIn(
                  delay: const Duration(milliseconds: 120),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('dept_${_selectedDepartment ?? "null"}'),
                    initialValue: _selectedDepartment,
                    decoration: InputDecoration(
                      labelText: "Department",
                      prefixIcon: const Icon(Icons.apartment),
                      filled: true,
                      fillColor: MyColors.surface1,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _departments
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedDepartment = v),
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Required";
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),

                SlideFadeIn(
                  delay: const Duration(milliseconds: 140),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('desig_${_selectedDesignation ?? "null"}'),
                    initialValue: _selectedDesignation,
                    decoration: InputDecoration(
                      labelText: "Designation",
                      prefixIcon: const Icon(Icons.work),
                      filled: true,
                      fillColor: MyColors.surface1,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _designations
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedDesignation = v),
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Required";
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 28),

                // Save button
                SlideFadeIn(
                  delay: const Duration(milliseconds: 160),
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              "Save Changes",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: MyColors.background,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
