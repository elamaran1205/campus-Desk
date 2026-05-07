import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/app_states.dart';
import 'package:academic_project/Utils/widgets/slide_fade_in.dart';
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
      final accessKey = _auth.accessKey;
      if (accessKey == null || accessKey.isEmpty) {
        setState(() {
          _error = "Access key not found. Please re-login.";
          _isLoading = false;
        });
        return;
      }

      final results = await Future.wait(
        _collections.map((c) => _firestore
            .collection(c)
            .where("accessKey", isEqualTo: accessKey)
            .orderBy("uploadedAt", descending: true)
            .get()),
      );

      final groups = <_ResourceGroup>[];
      for (int i = 0; i < _collections.length; i++) {
        final docs = results[i].docs;
        if (docs.isNotEmpty) {
          final meta = _groupMeta[_collections[i]]!;
          groups.add(_ResourceGroup(
            title: meta.title,
            icon: meta.icon,
            gradient: meta.gradient,
            collection: _collections[i],
            docs: docs,
          ));
        }
      }

      setState(() {
        _groups = groups;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = "Failed to load resources: $e";
        _isLoading = false;
      });
    }
  }

  String _extractUrl(Map<String, dynamic> data) {
    // Check all possible URL field patterns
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

  Future<void> _deleteResource(
    String collection,
    QueryDocumentSnapshot doc,
  ) async {
    final data = doc.data() as Map<String, dynamic>;
    final title = data["title"] ?? data["name"] ?? "Untitled";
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
      // Delete from Firebase Storage if URL exists
      if (url.isNotEmpty) {
        try {
          final storageRef = _storage.refFromURL(url);
          await storageRef.delete();
        } catch (_) {
          // If Storage delete fails, still proceed to delete Firestore doc
        }
      }

      // Delete Firestore document
      await _firestore.collection(collection).doc(doc.id).delete();

      // Update local state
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
            onDelete: _deleteResource,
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
  final Future<void> Function(String collection, QueryDocumentSnapshot doc) onDelete;

  const _ResourceGroupCard({
    required this.group,
    required this.deletingIds,
    required this.onDelete,
  });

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
            final title = data["title"] ?? data["name"] ?? "Untitled";
            final isDeleting = deletingIds.contains(doc.id);

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.15),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (data["description"] != null &&
                            (data["description"] as String).isNotEmpty)
                          Text(
                            data["description"],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: MyColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: isDeleting
                        ? const Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : IconButton(
                            onPressed: () => onDelete(group.collection, doc),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Color(0xFFB71C1C),
                              size: 20,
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
            );
          }),
        ],
      ),
    );
  }
}
