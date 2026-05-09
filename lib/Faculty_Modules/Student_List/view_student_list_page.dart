import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/user_model.dart';
import 'package:academic_project/Utils/widgets/app_fields.dart';
import 'package:academic_project/Utils/widgets/app_states.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ViewStudentListPage extends StatefulWidget {
  const ViewStudentListPage({super.key});

  @override
  State<ViewStudentListPage> createState() => _ViewStudentListPageState();
}

class _ViewStudentListPageState extends State<ViewStudentListPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

  List<UserModel> _students = [];
  List<UserModel> _filteredStudents = [];
  String _searchQuery = "";
  bool _isLoading = true;
  bool? _hasError;
  bool _listenerStarted = false;

  @override
  void initState() {
    super.initState();
    // Don't start the snapshot listener until we have a valid faculty UID.
    // Use a reactive worker that fires when the auth state is ready.
    _startListenerWhenReady();
  }

  @override
  void dispose() {
    super.dispose();
  }

  /// Waits for a valid authenticated faculty UID before starting the
  /// real-time snapshot listener.  This prevents the "No students" bug
  /// that occurs when the listener fires before the faculty session is
  /// fully restored after creating a student account.
  void _startListenerWhenReady() {
    final uid = _auth.currentUid;
    if (uid != null && !_listenerStarted) {
      _listenStudents(uid);
      return;
    }

    // UID not ready yet — wait for auth state to stabilise.
    setState(() {
      _isLoading = true;
      _hasError = null;
    });

    _auth.currentUser.listen((user) {
      if (user != null && !_listenerStarted) {
        _listenStudents(user.uid);
      }
    });
  }

  /// Listen to real-time snapshot so newly created students appear
  /// immediately without requiring a page reload.
  void _listenStudents(String uid) {
    _listenerStarted = true;
    setState(() {
      _isLoading = true;
      _hasError = null;
    });

    _firestore
        .collection("users")
        .where("role", isEqualTo: "student")
        .where("createdByFacultyUid", isEqualTo: uid)
        .orderBy("createdAt", descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        if (!mounted) return;
        _students = snapshot.docs
            .map((doc) => UserModel.fromFirestore(doc.data(), doc.id))
            .toList();
        _filteredStudents = List.from(_students);
        _applyFilter();
        setState(() {
          _isLoading = false;
          _hasError = false;
        });
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      },
    );
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query.trim().toLowerCase();
      _applyFilter();
    });
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredStudents = List.from(_students);
    } else {
      _filteredStudents = _students.where((u) {
        return u.name.toLowerCase().contains(_searchQuery) ||
            u.email.toLowerCase().contains(_searchQuery) ||
            u.department.toLowerCase().contains(_searchQuery);
      }).toList();
    }
  }

  Future<void> _deleteStudent(UserModel student) async {
    final confirmed = await Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, size: 48, color: Color(0xFFEF6C00)),
              const SizedBox(height: 16),
              const Text(
                "Delete Student Account",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "Are you sure you want to delete the account for\n${student.name}?",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: MyColors.textSecondary),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Cancel"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB71C1C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Delete"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true) return;

    try {
      // Delete student from Firebase Auth first (via admin SDK or custom function)
      // For client-side, delete the Firestore document
      await _firestore.collection("users").doc(student.uid).delete();

      setState(() {
        _students.removeWhere((s) => s.uid == student.uid);
        _applyFilter();
      });

      if (mounted) {
        Get.snackbar(
          "Deleted",
          "${student.name}'s account has been removed.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF2E7D32),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to delete account: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFB71C1C),
        colorText: Colors.white,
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
          "My Students",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasError == true) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              "Failed to load students",
              style: TextStyle(fontSize: 16, color: MyColors.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _startListenerWhenReady,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (_students.isEmpty) {
      return const AnimatedBodySwitcher(
        child: EmptyState(
          icon: Icons.school_outlined,
          title: "No students found",
          subtitle: "Students you create will appear here.",
        ),
      );
    }

    return Column(
      children: [
        SlideFadeIn(
          delay: const Duration(milliseconds: 40),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: AppSearchField(
              hintText: "Search by name, email or department",
              onChanged: _onSearch,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(
                "${_filteredStudents.length} ${_filteredStudents.length == 1 ? "student" : "students"}",
                style: const TextStyle(
                  fontSize: 12,
                  color: MyColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _filteredStudents.isEmpty
              ? const AnimatedBodySwitcher(
                  child: EmptyState(
                    icon: Icons.search_off,
                    title: "No matching students",
                    subtitle: "Try a different search term.",
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredStudents.length,
                  itemBuilder: (context, index) {
                    final student = _filteredStudents[index];
                    return SlideFadeIn(
                      delay: Duration(milliseconds: 40 + (index * 30)),
                      child: _StudentCard(
                        student: student,
                        onDelete: () => _deleteStudent(student),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _StudentCard extends StatefulWidget {
  final UserModel student;
  final VoidCallback onDelete;

  const _StudentCard({required this.student, required this.onDelete});

  @override
  State<_StudentCard> createState() => _StudentCardState();
}

class _StudentCardState extends State<_StudentCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.student;
    final gradient = const LinearGradient(
      colors: [Color(0xFFEF6C00), Color(0xFFFFA726)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: MyColors.surface1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: gradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.school_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          s.department,
                          style: const TextStyle(
                            fontSize: 12,
                            color: MyColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: MyColors.textSecondary,
                  ),
                ],
              ),
              if (_expanded) ...[
                const Divider(height: 24),
                _detailRow("Email", s.email),
                _detailRow("Phone", s.phoneNumber),
                if (s.year != null) _detailRow("Year", s.year!),
                if (s.batch != null) _detailRow("Batch", s.batch!),
                if (s.createdAt != null)
                  _detailRow(
                    "Created",
                    "${s.createdAt!.day}/${s.createdAt!.month}/${s.createdAt!.year}",
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: widget.onDelete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text("Delete Account"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB71C1C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: MyColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
