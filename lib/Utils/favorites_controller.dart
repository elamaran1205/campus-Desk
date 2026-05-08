import 'package:academic_project/Utils/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class FavoritesController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

  final RxSet<String> favoriteIds = <String>{}.obs;
  final RxList<Map<String, dynamic>> favoritesList = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;

  static FavoritesController get to => Get.find<FavoritesController>();

  bool isFavorite(String resourceId) => favoriteIds.contains(resourceId);

  Future<void> fetchFavorites() async {
    final uid = _auth.currentUid;
    if (uid == null) return;

    isLoading.value = true;
    try {
      final snapshot = await _firestore
          .collection("users")
          .doc(uid)
          .collection("favorites")
          .orderBy("createdAt", descending: true)
          .get();

      favoriteIds.clear();
      favoritesList.clear();

      for (final doc in snapshot.docs) {
        final data = doc.data();
        favoriteIds.add(data["resourceId"] as String);
        favoritesList.add({...data, "id": doc.id});
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFavorite({
    required String resourceId,
    required String resourceType,
    required String title,
    required String fileUrl,
    required String department,
    String? uploadedByName,
  }) async {
    final uid = _auth.currentUid;
    if (uid == null) return;

    if (favoriteIds.contains(resourceId)) {
      await _removeFavorite(uid, resourceId);
    } else {
      await _addFavorite(
        uid: uid,
        resourceId: resourceId,
        resourceType: resourceType,
        title: title,
        fileUrl: fileUrl,
        department: department,
        uploadedByName: uploadedByName,
      );
    }
  }

  Future<void> _addFavorite({
    required String uid,
    required String resourceId,
    required String resourceType,
    required String title,
    required String fileUrl,
    required String department,
    String? uploadedByName,
  }) async {
    try {
      await _firestore
          .collection("users")
          .doc(uid)
          .collection("favorites")
          .doc(resourceId)
          .set({
        "resourceId": resourceId,
        "resourceType": resourceType,
        "title": title,
        "fileUrl": fileUrl,
        "department": department,
        "uploadedByName": uploadedByName ?? "",
        "createdAt": FieldValue.serverTimestamp(),
      });
      favoriteIds.add(resourceId);
      favoritesList.insert(0, {
        "resourceId": resourceId,
        "resourceType": resourceType,
        "title": title,
        "fileUrl": fileUrl,
        "department": department,
        "uploadedByName": uploadedByName ?? "",
        "createdAt": DateTime.now(),
        "id": resourceId,
      });
    } catch (_) {}
  }

  Future<void> _removeFavorite(String uid, String resourceId) async {
    try {
      await _firestore
          .collection("users")
          .doc(uid)
          .collection("favorites")
          .doc(resourceId)
          .delete();
      favoriteIds.remove(resourceId);
      favoritesList.removeWhere((f) => f["resourceId"] == resourceId);
    } catch (_) {}
  }

  Future<void> removeFavoriteById(String docId) async {
    final uid = _auth.currentUid;
    if (uid == null) return;

    try {
      await _firestore
          .collection("users")
          .doc(uid)
          .collection("favorites")
          .doc(docId)
          .delete();
      favoriteIds.remove(docId);
      favoritesList.removeWhere((f) => f["id"] == docId);
    } catch (_) {}
  }
}
