import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/user_model.dart';
import 'package:academic_project/Utils/widgets/app_fields.dart';
import 'package:academic_project/Utils/widgets/app_states.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ViewAccountsPage extends StatefulWidget {
  final String role;
  const ViewAccountsPage({super.key, required this.role});

  @override
  State<ViewAccountsPage> createState() => _ViewAccountsPageState();
}

class _ViewAccountsPageState extends State<ViewAccountsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late Future<QuerySnapshot> _accountsFuture;

  List<UserModel> _allUsers = [];
  List<UserModel> _filteredUsers = [];
  String _searchQuery = "";
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _fetchAccounts();
  }

  void _fetchAccounts() {
    _hasLoaded = false;
    _accountsFuture = _firestore
        .collection("users")
        .where("role", isEqualTo: widget.role)
        .orderBy("createdAt", descending: true)
        .get();
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query.trim().toLowerCase();
      _applyFilter();
    });
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredUsers = List.from(_allUsers);
    } else {
      _filteredUsers = _allUsers.where((u) {
        return u.name.toLowerCase().contains(_searchQuery) ||
            u.email.toLowerCase().contains(_searchQuery) ||
            u.department.toLowerCase().contains(_searchQuery);
      }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFaculty = widget.role == "faculty";
    final gradient = isFaculty
        ? const LinearGradient(colors: [Color(0xFF283593), Color(0xFF5C6BC0)])
        : const LinearGradient(colors: [Color(0xFFEF6C00), Color(0xFFFFA726)]);

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: gradient)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "${isFaculty ? "Faculty" : "Student"} Accounts",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: _accountsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(
                    "Failed to load accounts",
                    style: TextStyle(
                      fontSize: 16,
                      color: MyColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => _fetchAccounts());
                    },
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          // Populate list only once
          if (!_hasLoaded) {
            _allUsers = docs
                .map((doc) => UserModel.fromFirestore(
                      doc.data() as Map<String, dynamic>,
                      doc.id,
                    ))
                .toList();
            _filteredUsers = List.from(_allUsers);
            _hasLoaded = true;
          }

          if (_allUsers.isEmpty) {
            return Center(
              child: AnimatedBodySwitcher(
                child: EmptyState(
                  icon:
                      isFaculty ? Icons.person_off : Icons.school_outlined,
                  title: "No ${isFaculty ? "faculty" : "student"} accounts found",
                  subtitle: "Accounts will appear here once created.",
                ),
              ),
            );
          }

          return Column(
            children: [
              // Search bar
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

              // Result count
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      "${_filteredUsers.length} ${_filteredUsers.length == 1 ? "account" : "accounts"}",
                      style: const TextStyle(
                        fontSize: 12,
                        color: MyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Account list
              Expanded(
                child: _filteredUsers.isEmpty
                    ? const AnimatedBodySwitcher(
                        child: EmptyState(
                          icon: Icons.search_off,
                          title: "No matching accounts",
                          subtitle: "Try a different search term.",
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = _filteredUsers[index];
                          return SlideFadeIn(
                            delay: Duration(milliseconds: 40 + (index * 30)),
                            child: _AccountCard(
                              user: user,
                              gradient: gradient,
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AccountCard extends StatefulWidget {
  final UserModel user;
  final Gradient gradient;

  const _AccountCard({required this.user, required this.gradient});

  @override
  State<_AccountCard> createState() => _AccountCardState();
}

class _AccountCardState extends State<_AccountCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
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
                      gradient: widget.gradient,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      u.role == "faculty"
                          ? Icons.badge_outlined
                          : Icons.school_outlined,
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
                          u.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          u.department,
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
                _detailRow("Email", u.email),
                _detailRow("Phone", u.phoneNumber),
                _detailRow("Role", u.role.capitalizeFirst ?? u.role),
                if (u.designation != null)
                  _detailRow("Designation", u.designation!),
                if (u.year != null) _detailRow("Year", u.year!),
                if (u.accessKey != null && u.accessKey!.isNotEmpty)
                  _detailRow("Access Key", u.accessKey!),
                if (u.createdAt != null)
                  _detailRow(
                    "Created",
                    "${u.createdAt!.day}/${u.createdAt!.month}/${u.createdAt!.year}",
                  ),
                if (u.createdBy != null && u.createdBy!.isNotEmpty)
                  _detailRow("Created By", u.createdBy!),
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
            width: 90,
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
