import 'package:academic_project/Student_Modules/Lost_and_Found/Model_LostAndFound.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ControllerLostAndFound extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  RxList<LostAndFoundModel> allPosts = <LostAndFoundModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    fetchPosts();
    super.onInit();
  }

  Future<void> fetchPosts() async {
    isLoading.value = true;
    try {
      final snapshot = await firestore
          .collection("lost_and_found")
          .orderBy("createdAt", descending: true)
          .get();

      final data = snapshot.docs
          .map((doc) => LostAndFoundModel.fromFirestore(doc.data(), doc.id))
          .toList();

      allPosts.assignAll(data);
    } finally {
      isLoading.value = false;
    }
  }
}

