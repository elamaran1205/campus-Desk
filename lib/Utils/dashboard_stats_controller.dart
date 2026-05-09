import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class DashboardStatsController extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final RxInt labManualsCount = 0.obs;
  final RxInt subjectMaterialsCount = 0.obs;
  final RxInt questionPapersCount = 0.obs;
  final RxInt circularsCount = 0.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;

  /// When [uid] is provided, counts are filtered by uploadedByUid
  /// (faculty dashboard).  When null, global counts are returned
  /// (student dashboard).
  String? _filterUid;

  void setFilterUid(String? uid) {
    _filterUid = uid;
  }

  Future<int> _count(String collection) async {
    Query query = firestore.collection(collection);
    if (_filterUid != null) {
      query = query.where("uploadedByUid", isEqualTo: _filterUid);
    }
    final snapshot = await query.count().get();
    return snapshot.count ?? 0;
  }

  Future<void> fetchAllCounts({String? uid}) async {
    if (uid != null) _filterUid = uid;
    isLoading.value = true;
    hasError.value = false;
    try {
      final results = await Future.wait([
        _count("lab_manuals"),
        _count("subject_material"),
        _count("question_papers"),
        _count("circulars"),
      ]);

      labManualsCount.value = results[0];
      subjectMaterialsCount.value = results[1];
      questionPapersCount.value = results[2];
      circularsCount.value = results[3];
    } catch (_) {
      hasError.value = true;
      // Counts default to 0 on error
    } finally {
      isLoading.value = false;
    }
  }
}
