import 'package:academic_project/Student_Modules/Lost_and_Found/Model_LostAndFound.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ControllerLostAndFound extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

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
      Query query = firestore
          .collection("lost_and_found")
          .orderBy("createdAt", descending: true);

      final accessKey = _auth.accessKey;
      if (accessKey != null && accessKey.isNotEmpty) {
        query = query.where("accessKey", isEqualTo: accessKey);
      }

      final snapshot = await query.get();

      final data = snapshot.docs
          .map((doc) => LostAndFoundModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      allPosts.assignAll(data);
    } finally {
      isLoading.value = false;
    }
  }
}
