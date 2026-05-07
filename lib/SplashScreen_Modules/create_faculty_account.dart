import 'package:academic_project/SplashScreen_Modules/user_type.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class CreateFacultyAccountPage extends StatefulWidget {
  const CreateFacultyAccountPage({super.key});

  @override
  State<CreateFacultyAccountPage> createState() =>
      _CreateFacultyAccountPageState();
}

class _CreateFacultyAccountPageState extends State<CreateFacultyAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = Get.find<AuthService>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _accessKeyController = TextEditingController();

  String? _selectedDepartment;
  String? _selectedDesignation;
  bool _obscurePassword = true;

  final List<String> _departments = [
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

  final List<String> _designations = [
    "Professor",
    "Associate Professor",
    "Assistant Professor",
    "Lecturer",
    "Senior Lecturer",
    "HOD",
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _accessKeyController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
    _phoneController.clear();
    _accessKeyController.clear();
    setState(() {
      _selectedDepartment = null;
      _selectedDesignation = null;
    });
  }

  Future<void> _createAccount() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedDepartment == null) {
      _showError("Please select a department");
      return;
    }
    if (_selectedDesignation == null) {
      _showError("Please select a designation");
      return;
    }

    final result = await _authService.createUserAccount(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phoneNumber: _phoneController.text.trim(),
      role: "faculty",
      department: _selectedDepartment!,
      designation: _selectedDesignation,
      accessKey: _accessKeyController.text.trim(),
      createdBy: _authService.currentUid,
    );

    if (result.success) {
      _clearForm();
      Fluttertoast.showToast(
        msg: "Faculty account created successfully",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: const Color(0xFF2E7D32),
        textColor: Colors.white,
        fontSize: 14,
      );
      Get.offAll(() => const UserType());
    } else if (result.error != null) {
      _showError(result.error!);
    }
  }

  void _showError(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: const Color(0xFFB71C1C),
      textColor: Colors.white,
      fontSize: 14,
    );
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
          "Create Faculty",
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
                controller: _nameController,
                hint: "Full Name",
                icon: Icons.person,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return "Required";
                  if (v.trim().length < 2) return "Enter a valid name";
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _emailController,
                hint: "Email",
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return "Required";
                  if (!v.contains("@") || !v.contains(".")) {
                    return "Enter a valid email";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordController,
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
                  if (v.length < 6) return "At least 6 characters";
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _phoneController,
                hint: "Phone Number",
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return "Required";
                  if (v.trim().length < 10) return "Enter a valid phone number";
                  return null;
                },
              ),
              const SizedBox(height: 14),
              _buildDropdown(
                hint: "Department",
                icon: Icons.apartment,
                value: _selectedDepartment,
                items: _departments,
                onChanged: (v) => setState(() => _selectedDepartment = v),
              ),
              const SizedBox(height: 14),
              _buildDropdown(
                hint: "Designation",
                icon: Icons.work,
                value: _selectedDesignation,
                items: _designations,
                onChanged: (v) => setState(() => _selectedDesignation = v),
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _accessKeyController,
                hint: "Access Key (cannot be changed later)",
                icon: Icons.vpn_key,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return "Required";
                  if (v.trim().length < 3) return "At least 3 characters";
                  return null;
                },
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
                            'Create Faculty Account',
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
    String? Function(String?)? validator,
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
      validator: validator ??
          (v) {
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
