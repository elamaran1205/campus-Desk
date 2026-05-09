import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class CreateStudentAccountPage extends StatefulWidget {
  const CreateStudentAccountPage({super.key});

  @override
  State<CreateStudentAccountPage> createState() =>
      _CreateStudentAccountPageState();
}

class _CreateStudentAccountPageState extends State<CreateStudentAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = Get.find<AuthService>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String? selectedDepartment;
  String? selectedYear;
  String? selectedBatch;
  bool _obscurePassword = true;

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

  static const List<String> years = [
    "I",
    "II",
    "III",
    "IV",
  ];

  static const List<String> batches = [
    "2022",
    "2023",
    "2024",
    "2025",
  ];

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (selectedDepartment == null) {
      Get.snackbar("Required", "Please select a department");
      return;
    }
    if (selectedYear == null) {
      Get.snackbar("Required", "Please select a year");
      return;
    }
    if (selectedBatch == null) {
      Get.snackbar("Required", "Please select a batch");
      return;
    }

    final result = await _authService.createUserAccount(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
      phoneNumber: phoneController.text.trim(),
      role: "student",
      department: selectedDepartment!,
      year: selectedYear,
      batch: selectedBatch,
      createdBy: _authService.currentUid,
      createdByFacultyUid: _authService.currentUid,
    );

    if (result.success) {
      Fluttertoast.showToast(
        msg: "Student account created successfully",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: const Color(0xFF2E7D32),
        textColor: Colors.white,
        fontSize: 14,
      );
      Get.back();
    } else if (result.error != null) {
      Fluttertoast.showToast(
        msg: result.error!,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: const Color(0xFFB71C1C),
        textColor: Colors.white,
        fontSize: 14,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradient = const LinearGradient(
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
          "Create Student",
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
              _buildTextField(
                controller: nameController,
                hint: "Full Name",
                icon: Icons.person,
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: emailController,
                hint: "Email",
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  filled: true,
                  fillColor: MyColors.surface1,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Required";
                  if (v.length < 6) return "Min 6 characters";
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: phoneController,
                hint: "Phone Number",
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 14),
              _buildDropdown(
                hint: "Department",
                icon: Icons.apartment,
                value: selectedDepartment,
                items: departments,
                onChanged: (v) => setState(() => selectedDepartment = v),
              ),
              const SizedBox(height: 14),
              _buildDropdown(
                hint: "Year",
                icon: Icons.school,
                value: selectedYear,
                items: years,
                onChanged: (v) => setState(() => selectedYear = v),
              ),
              const SizedBox(height: 14),
              _buildDropdown(
                hint: "Batch",
                icon: Icons.date_range,
                value: selectedBatch,
                items: batches,
                onChanged: (v) => setState(() => selectedBatch = v),
              ),
              const SizedBox(height: 24),
              Obx(
                () => Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: _authService.isLoading.value
                        ? null
                        : _createAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _authService.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Create Student Account',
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
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: hint,
        prefixIcon: Icon(icon),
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
    );
  }

  Widget _buildDropdown({
    required String hint,
    required IconData icon,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      key: ValueKey('${hint}_$value'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: MyColors.surface1,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: onChanged,
    );
  }
}
