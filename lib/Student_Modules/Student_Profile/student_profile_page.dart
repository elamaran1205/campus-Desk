import 'dart:io';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/user_model.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StudentProfilePage extends StatefulWidget {
  const StudentProfilePage({super.key});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  final AuthService _auth = Get.find<AuthService>();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;

  String? _selectedDepartment;
  String? _selectedYear;
  String? _selectedBatch;
  File? _selectedImage;
  bool _isUploading = false;
  bool _isSaving = false;

  static const List<String> _years = [
    "I",
    "II",
    "III",
    "IV",
  ];

  static const List<String> _batches = [
    "2022",
    "2023",
    "2024",
    "2025",
  ];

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
  /// Called during init and after a successful save.
  void _syncDropdownsFromUser(UserModel? user) {
    setState(() {
      _selectedDepartment = _safeDropdownValue(user?.department, _departments);
      _selectedYear = _safeDropdownValue(user?.year, _years);
      _selectedBatch = _safeDropdownValue(user?.batch, _batches);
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
      year: _selectedYear,
      batch: _selectedBatch,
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
      // Re-sync dropdowns from refreshed Firestore data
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
    const gradient = LinearGradient(
      colors: [Color(0xFFEF6C00), Color(0xFFFFA726)],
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
                              color: const Color(
                                0xFFEF6C00,
                              ).withValues(alpha: 0.3),
                              width: 3,
                            ),
                            image: _selectedImage != null
                                ? DecorationImage(
                                    image: FileImage(_selectedImage!),
                                    fit: BoxFit.cover,
                                  )
                                : (user.profileImageUrl != null
                                      ? DecorationImage(
                                          image: NetworkImage(
                                            user.profileImageUrl!,
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null),
                          ),
                          child:
                              (_selectedImage == null &&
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
                              color: const Color(0xFFEF6C00),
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

                // Editable Name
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

                // Editable Phone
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

                // Editable Department (dropdown)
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
                      if (v == null || v.trim().isEmpty) return "Required";
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Editable Year (dropdown)
                SlideFadeIn(
                  delay: const Duration(milliseconds: 140),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('year_${_selectedYear ?? "null"}'),
                    initialValue: _selectedYear,
                    decoration: InputDecoration(
                      labelText: "Year",
                      prefixIcon: const Icon(Icons.school),
                      filled: true,
                      fillColor: MyColors.surface1,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _years
                        .map((y) => DropdownMenuItem(value: y, child: Text(y)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedYear = v),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Required";
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Editable Batch (dropdown)
                SlideFadeIn(
                  delay: const Duration(milliseconds: 160),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('batch_${_selectedBatch ?? "null"}'),
                    initialValue: _selectedBatch,
                    decoration: InputDecoration(
                      labelText: "Batch",
                      prefixIcon: const Icon(Icons.date_range),
                      filled: true,
                      fillColor: MyColors.surface1,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _batches
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedBatch = v),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Required";
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Read-only info: Role
                SlideFadeIn(
                  delay: const Duration(milliseconds: 180),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: MyColors.surface1,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.badge,
                          size: 20,
                          color: MyColors.textSecondary,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Role",
                              style: TextStyle(
                                fontSize: 12,
                                color: MyColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.role.capitalizeFirst ?? user.role,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Created date
                if (user.createdAt != null)
                  SlideFadeIn(
                    delay: const Duration(milliseconds: 200),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: MyColors.surface1,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 20,
                            color: MyColors.textSecondary,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Account Created",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: MyColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "${user.createdAt!.day}/${user.createdAt!.month}/${user.createdAt!.year}",
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 28),

                // Save button
                SlideFadeIn(
                  delay: const Duration(milliseconds: 220),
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
