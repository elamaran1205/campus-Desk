import 'package:academic_project/Utils/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class DashboardStatsController extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthService authService = Get.find<AuthService>();

  final RxInt labManualsCount = 0.obs;
  final RxInt subjectMaterialsCount = 0.obs;
  final RxInt questionPapersCount = 0.obs;
  final RxInt circularsCount = 0.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    fetchAllCounts();
    super.onInit();
  }

  String? get _accessKey => authService.accessKey;

  Future<int> _countWithAccessKey(String collection) async {
    AggregateQuery query;
    if (_accessKey != null && _accessKey!.isNotEmpty) {
      query = firestore
          .collection(collection)
          .where("accessKey", isEqualTo: _accessKey)
          .count();
    } else {
      query = firestore.collection(collection).count();
    }
    final snapshot = await query.get();
    return snapshot.count ?? 0;
  }

  Future<void> fetchAllCounts() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _countWithAccessKey("lab_manuals"),
        _countWithAccessKey("subject_material"),
        _countWithAccessKey("question_papers"),
        _countWithAccessKey("circulars"),
      ]);

      labManualsCount.value = results[0];
      subjectMaterialsCount.value = results[1];
      questionPapersCount.value = results[2];
      circularsCount.value = results[3];
    } catch (_) {
      // Silently handle — counts default to 0
    } finally {
      isLoading.value = false;
    }
  }
}
