import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class DashboardStatsController extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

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

  Future<int> _countAll(String collection) async {
    final query = firestore.collection(collection).count();
    final snapshot = await query.get();
    return snapshot.count ?? 0;
  }

  Future<void> fetchAllCounts() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _countAll("lab_manuals"),
        _countAll("subject_material"),
        _countAll("question_papers"),
        _countAll("circulars"),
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
