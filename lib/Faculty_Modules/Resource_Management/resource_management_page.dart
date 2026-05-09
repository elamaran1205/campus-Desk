import 'package:academic_project/Student_Modules/Circulars/Detail_Circular.dart';
import 'package:academic_project/Student_Modules/Circulars/Model_Circular.dart';
import 'package:academic_project/Student_Modules/Common/file_viewer_page.dart';
import 'package:academic_project/Student_Modules/Lab_Manuals/labManual_DetailPage.dart';
import 'package:academic_project/Student_Modules/Lab_Manuals/labManual_model.dart';
import 'package:academic_project/Student_Modules/Question_Papers/Detail_QuestionPaper.dart';
import 'package:academic_project/Student_Modules/Question_Papers/Model_QuestionPaper.dart';
import 'package:academic_project/Student_Modules/Subject_Materials/Detail_SubjectMaterial.dart';
import 'package:academic_project/Student_Modules/Subject_Materials/Model_SubjectMaterial.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/app_states.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
import 'package:academic_project/Utils/widgets/status_chip.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class _ResourceGroup {
  final String title;
  final IconData icon;
  final Gradient gradient;
  final String collection;
  final List<QueryDocumentSnapshot> docs;

  _ResourceGroup({
    required this.title,
    required this.icon,
    required this.gradient,
    required this.collection,
    required this.docs,
  });
}

class ResourceManagementPage extends StatefulWidget {
  const ResourceManagementPage({super.key});

  @override
  State<ResourceManagementPage> createState() => _ResourceManagementPageState();
}

class _ResourceManagementPageState extends State<ResourceManagementPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final AuthService _auth = Get.find<AuthService>();

  List<_ResourceGroup> _groups = [];
  bool _isLoading = true;
  String? _error;
  final Set<String> _deletingIds = {};
  final Set<String> _updatingStatusIds = {};

  static const _collections = [
    "lab_manuals",
    "subject_material",
    "question_papers",
    "circulars",
    "lost_and_found",
  ];

  static const _groupMeta = {
    "lab_manuals": _ResourceGroupMeta(
      title: "Lab Manuals",
      icon: Icons.menu_book,
      gradient: LinearGradient(
        colors: [Color(0xFF56CCF2), Color(0xFF2F80ED)],
      ),
    ),
    "subject_material": _ResourceGroupMeta(
      title: "Subject Materials",
      icon: Icons.auto_stories,
      gradient: LinearGradient(
        colors: [Color.fromARGB(255, 249, 163, 87), Color(0xFFF2C94C)],
      ),
    ),
    "question_papers": _ResourceGroupMeta(
      title: "Question Papers",
      icon: Icons.description,
      gradient: LinearGradient(
        colors: [Color(0xFFD7CCC8), Color(0xFFBCAAA4)],
      ),
    ),
    "circulars": _ResourceGroupMeta(
      title: "Circulars",
      icon: Icons.campaign,
      gradient: LinearGradient(
        colors: [Color(0xFFB3E5FC), Color(0xFF81D4FA)],
      ),
    ),
    "lost_and_found": _ResourceGroupMeta(
      title: "Lost & Found",
      icon: Icons.search,
      gradient: LinearGradient(
        colors: [Color(0xFFEB5757), Color(0xFFB71C1C)],
      ),
    ),
  };

  @override
  void initState() {
    super.initState();
    _fetchResources();
  }

  Future<void> _fetchResources() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final uid = _auth.currentUid;
      if (uid == null) {
        setState(() {
          _error = "User not authenticated. Please re-login.";
          _isLoading = false;
        });
        return;
      }

      final groups = <_ResourceGroup>[];

      await Future.wait(_collections.map((c) async {
        try {
          final snapshot = await _firestore
              .collection(c)
              .where("uploadedByUid", isEqualTo: uid)
              .orderBy("uploadedAt", descending: true)
              .get();

          if (snapshot.docs.isNotEmpty) {
            groups.add(_ResourceGroup(
              title: _groupMeta[c]!.title,
              icon: _groupMeta[c]!.icon,
              gradient: _groupMeta[c]!.gradient,
              collection: c,
              docs: snapshot.docs,
            ));
          }
        } catch (e) {
          final msg = e.toString();
          if (msg.contains("index") || msg.contains("FAILED_PRECONDITION")) {
            final snapshot = await _firestore
                .collection(c)
                .where("uploadedByUid", isEqualTo: uid)
                .get();
            snapshot.docs.sort(
              (a, b) {
                final aTime = _extractTimestamp(a.data()["uploadedAt"]);
                final bTime = _extractTimestamp(b.data()["uploadedAt"]);
                return bTime.compareTo(aTime);
              },
            );
            if (snapshot.docs.isNotEmpty) {
              groups.add(_ResourceGroup(
                title: _groupMeta[c]!.title,
                icon: _groupMeta[c]!.icon,
                gradient: _groupMeta[c]!.gradient,
                collection: c,
                docs: snapshot.docs,
              ));
            }
          } else {
            rethrow;
          }
        }
      }));

      setState(() {
        _groups = groups;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = "Failed to load resources. If indexes are still building, "
            "please wait a few minutes and retry.\n\n$e";
        _isLoading = false;
      });
    }
  }

  int _extractTimestamp(dynamic value) {
    if (value is Timestamp) return value.millisecondsSinceEpoch;
    if (value is DateTime) return value.millisecondsSinceEpoch;
    return 0;
  }

  String _resourceTitle(String collection, Map<String, dynamic> data) {
    return _ResourceGroupCard.resourceTitle(collection, data);
  }

  String _extractUrl(Map<String, dynamic> data) {
    final file = data["file"];
    if (file is Map) {
      final url = file["url"];
      if (url is String && url.isNotEmpty) return url;
    }
    final pdf = data["pdf"];
    if (pdf is Map) {
      final url = pdf["url"];
      if (url is String && url.isNotEmpty) return url;
    }
    final image = data["image"];
    if (image is Map) {
      final url = image["url"];
      if (url is String && url.isNotEmpty) return url;
    }
    final directUrl = data["url"];
    if (directUrl is String && directUrl.isNotEmpty) return directUrl;
    return "";
  }

  Future<void> _updateStatus(
    String collection,
    QueryDocumentSnapshot doc,
    String newStatus,
  ) async {
    if (collection != "lost_and_found") return;

    setState(() => _updatingStatusIds.add(doc.id));

    try {
      await _firestore.collection(collection).doc(doc.id).update({
        "status": newStatus,
      });

      // Update local state immediately
      setState(() {
        final data = doc.data() as Map<String, dynamic>;
        data["status"] = newStatus;
        _updatingStatusIds.remove(doc.id);
      });

      if (mounted) {
        Get.snackbar(
          "Status Updated",
          "Changed to $newStatus",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF2E7D32),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      setState(() => _updatingStatusIds.remove(doc.id));
      Get.snackbar(
        "Error",
        "Failed to update status: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFB71C1C),
        colorText: Colors.white,
      );
    }
  }

  Future<void> _deleteResource(
    String collection,
    QueryDocumentSnapshot doc,
  ) async {
    final data = doc.data() as Map<String, dynamic>;
    final title = _resourceTitle(collection, data);
    final url = _extractUrl(data);

    final confirmed = await Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, size: 48, color: Color(0xFFB71C1C)),
              const SizedBox(height: 16),
              const Text(
                "Delete Resource",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "Are you sure you want to delete\n\"$title\"?",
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

    setState(() => _deletingIds.add(doc.id));

    try {
      if (url.isNotEmpty) {
        try {
          final storageRef = _storage.refFromURL(url);
          await storageRef.delete();
        } catch (_) {}
      }

      await _firestore.collection(collection).doc(doc.id).delete();

      setState(() {
        _deletingIds.remove(doc.id);
        for (final group in _groups) {
          if (group.collection == collection) {
            group.docs.removeWhere((d) => d.id == doc.id);
          }
        }
        _groups.removeWhere((g) => g.docs.isEmpty);
      });

      if (mounted) {
        Get.snackbar(
          "Deleted",
          "\"$title\" has been removed.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF2E7D32),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      setState(() => _deletingIds.remove(doc.id));
      Get.snackbar(
        "Error",
        "Failed to delete: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFB71C1C),
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradient = const LinearGradient(
      colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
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
          "Resource Management",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _isLoading ? null : _fetchResources,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(fontSize: 16, color: MyColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchResources,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (_groups.isEmpty) {
      return const AnimatedBodySwitcher(
        child: EmptyState(
          icon: Icons.folder_off_outlined,
          title: "No resources found",
          subtitle: "Resources you upload will appear here.",
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _groups.length,
      itemBuilder: (context, index) {
        final group = _groups[index];
        return SlideFadeIn(
          delay: Duration(milliseconds: 60 + (index * 40)),
          child: _ResourceGroupCard(
            group: group,
            deletingIds: _deletingIds,
            updatingStatusIds: _updatingStatusIds,
            onDelete: _deleteResource,
            onUpdateStatus: _updateStatus,
          ),
        );
      },
    );
  }
}

class _ResourceGroupMeta {
  final String title;
  final IconData icon;
  final Gradient gradient;

  const _ResourceGroupMeta({
    required this.title,
    required this.icon,
    required this.gradient,
  });
}

class _ResourceGroupCard extends StatelessWidget {
  final _ResourceGroup group;
  final Set<String> deletingIds;
  final Set<String> updatingStatusIds;
  final Future<void> Function(String collection, QueryDocumentSnapshot doc) onDelete;
  final Future<void> Function(String collection, QueryDocumentSnapshot doc, String newStatus) onUpdateStatus;

  const _ResourceGroupCard({
    required this.group,
    required this.deletingIds,
    required this.updatingStatusIds,
    required this.onDelete,
    required this.onUpdateStatus,
  });

  static const List<String> _statusOptions = ["Lost", "Found", "Claimed"];

  static String resourceTitle(String collection, Map<String, dynamic> data) {
    switch (collection) {
      case "lab_manuals":
        return data["labManualName"] as String? ?? data["title"] as String? ?? "Untitled";
      case "subject_material":
        return data["subjectMaterialName"] as String? ?? data["title"] as String? ?? "Untitled";
      case "question_papers":
        return data["questionPaperTitle"] as String? ?? data["title"] as String? ?? "Untitled";
      case "circulars":
        return data["title"] as String? ?? "Untitled";
      case "lost_and_found":
        return data["title"] as String? ?? "Untitled";
      default:
        return data["title"] as String? ?? data["name"] as String? ?? "Untitled";
    }
  }

  static String resourceSubjectCode(String collection, Map<String, dynamic> data) {
    if (collection == "lab_manuals" ||
        collection == "subject_material" ||
        collection == "question_papers") {
      return data["subjectCode"] as String? ?? "";
    }
    return "";
  }

  static String resourceDescription(String collection, Map<String, dynamic> data) {
    if (collection == "circulars" || collection == "lost_and_found") {
      return data["description"] as String? ?? "";
    }
    return "";
  }

  static String extractFileName(Map<String, dynamic> data) {
    for (final key in ["file", "pdf", "image"]) {
      final entry = data[key];
      if (entry is Map) {
        final name = entry["name"];
        if (name is String && name.isNotEmpty) return name;
      }
    }
    return "";
  }

  static String extractFileUrl(Map<String, dynamic> data) {
    for (final key in ["file", "pdf", "image"]) {
      final entry = data[key];
      if (entry is Map) {
        final url = entry["url"];
        if (url is String && url.isNotEmpty) return url;
      }
    }
    final directUrl = data["url"];
    if (directUrl is String && directUrl.isNotEmpty) return directUrl;
    return "";
  }

  static String extractFileType(Map<String, dynamic> data) {
    for (final key in ["file", "image"]) {
      final entry = data[key];
      if (entry is Map) {
        final type = entry["type"];
        if (type is String && type.isNotEmpty) return type;
      }
    }
    // pdf type is implied for the "pdf" key
    if (data["pdf"] is Map) return "pdf";
    // infer from url extension
    final url = extractFileUrl(data);
    if (url.toLowerCase().contains(".pdf")) return "pdf";
    return "image";
  }

  static String formatTimestamp(Timestamp? ts) {
    if (ts == null) return "";
    final dt = ts.toDate();
    final months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    ];
    final day = dt.day;
    final month = months[dt.month - 1];
    final year = dt.year;
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? "PM" : "AM";
    return "$day $month $year • $hour:$minute $ampm";
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: MyColors.surface1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              gradient: group.gradient,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                Icon(group.icon, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(
                  "${group.title} (${group.docs.length})",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          // Items
          ...group.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final title = resourceTitle(group.collection, data);
            final fileUrl = extractFileUrl(data);
            final fileName = extractFileName(data);
            final isDeleting = deletingIds.contains(doc.id);
            final isLostFound = group.collection == "lost_and_found";
            final currentStatus = data["status"] as String? ?? "Lost";
            final department = data["department"] as String?;
            final year = data["year"] as String?;
            final semester = data["semester"] as String?;
            final staffName = data["staffName"] as String?;
            final uploadedAt = data["uploadedAt"] as Timestamp?;
            final subjectCode = resourceSubjectCode(group.collection, data);
            final description = resourceDescription(group.collection, data);

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.15),
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title row with status chip
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (isLostFound) ...[
                        const SizedBox(width: 8),
                        StatusChip(status: currentStatus),
                      ],
                    ],
                  ),

                  // Subject Code + Description for circulars/lost
                  if (subjectCode.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          Icon(Icons.tag, size: 13, color: MyColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            "Code: $subjectCode",
                            style: const TextStyle(
                              fontSize: 12,
                              color: MyColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Description (circulars / lost & found)
                  if (description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: MyColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ),

                  // Metadata row: Department, Year, Semester
                  if (department != null || year != null || semester != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (department != null) _metaChip(department, Icons.apartment),
                          if (year != null) _metaChip(year, Icons.calendar_today),
                          if (semester != null) _metaChip("Sem $semester", Icons.school),
                        ],
                      ),
                    ),

                  // Staff name
                  if (staffName != null && staffName.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          Icon(Icons.person_outline, size: 13, color: MyColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            staffName,
                            style: const TextStyle(
                              fontSize: 12,
                              color: MyColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // File name
                  if (fileName.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.insert_drive_file_outlined, size: 13, color: MyColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: MyColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Upload date
                  if (uploadedAt != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.access_time, size: 13, color: MyColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            formatTimestamp(uploadedAt),
                            style: const TextStyle(
                              fontSize: 12,
                              color: MyColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Lost & Found status chips
                  if (isLostFound)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          ..._statusOptions.map((status) {
                            final isActive = currentStatus == status;
                            final isLoading = updatingStatusIds.contains(doc.id);
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: InkWell(
                                onTap: isLoading
                                    ? null
                                    : () => onUpdateStatus(
                                          group.collection,
                                          doc,
                                          status,
                                        ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? _chipColor(status).withValues(alpha: 0.15)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isActive
                                          ? _chipColor(status)
                                          : Colors.grey.shade300,
                                    ),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 12,
                                          height: 12,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1.5,
                                          ),
                                        )
                                      : Text(
                                          status,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isActive
                                                ? _chipColor(status)
                                                : Colors.grey.shade500,
                                          ),
                                        ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                  // Action buttons: View + Delete
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // View button
                        if (fileUrl.isNotEmpty)
                          SizedBox(
                            height: 32,
                            child: OutlinedButton.icon(
                              onPressed: () => _openDetailPage(
                                group.collection,
                                data,
                                doc.id,
                                title,
                                fileUrl,
                                group.gradient,
                              ),
                              icon: const Icon(Icons.visibility_outlined, size: 16),
                              label: const Text("View", style: TextStyle(fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        // Delete button
                        SizedBox(
                          width: 32,
                          height: 32,
                          child: isDeleting
                              ? const Center(
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                )
                              : IconButton(
                                  onPressed: () => onDelete(group.collection, doc),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Color(0xFFB71C1C),
                                    size: 18,
                                  ),
                                  padding: EdgeInsets.zero,
                                  style: IconButton.styleFrom(
                                    backgroundColor: const Color(0xFFB71C1C).withValues(alpha: 0.1),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  void _openDetailPage(
    String collection,
    Map<String, dynamic> data,
    String docId,
    String title,
    String fileUrl,
    Gradient gradient,
  ) {
    switch (collection) {
      case "lab_manuals":
        final model = LabManualModel.fromFirestore(data, docId);
        Get.to(() => LabManualDetailPage(manual: model, gradient: gradient));
        break;
      case "subject_material":
        final model = SubjectMaterialModel.fromFirestore(data, docId);
        Get.to(() => SubjectMaterialDetailPage(manual: model, gradient: gradient));
        break;
      case "question_papers":
        final model = QuestionPaperModel.fromFirestore(data, docId);
        Get.to(() => QuestionPaperDetailPage(paper: model, gradient: gradient));
        break;
      case "circulars":
        final model = CircularModel.fromFirestore(data, docId);
        Get.to(() => CircularDetailPage(circular: model, gradient: gradient));
        break;
      case "lost_and_found":
        Get.to(() => FileViewerPage(
              title: title,
              url: fileUrl,
              fileType: extractFileType(data),
            ));
        break;
      default:
        if (fileUrl.isNotEmpty) {
          Get.to(() => FileViewerPage(title: title, url: fileUrl));
        }
    }
  }

  Widget _metaChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: MyColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: MyColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _chipColor(String status) {
    switch (status.toLowerCase()) {
      case "lost":
        return const Color(0xFFE65100);
      case "found":
        return const Color(0xFF2E7D32);
      case "claimed":
        return const Color(0xFF1565C0);
      default:
        return Colors.grey;
    }
  }
}
