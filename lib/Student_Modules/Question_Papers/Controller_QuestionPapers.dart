import 'package:academic_project/Student_Modules/Question_Papers/Model_QuestionPaper.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ControllerQuestionPapers extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

  RxList<QuestionPaperModel> allQuestionPapers = <QuestionPaperModel>[].obs;
  RxList<QuestionPaperModel> filteredQuestionPapers =
      <QuestionPaperModel>[].obs;

  RxString selectedYear = "All".obs;
  RxString selectedDepartment = "All".obs;
  RxString searchQuery = "".obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    fetchQuestionPapers();
    super.onInit();
  }

  Future<void> fetchQuestionPapers() async {
    isLoading.value = true;
    Query query = firestore
        .collection("question_papers")
        .orderBy("createdAt", descending: true);

    final accessKey = _auth.accessKey;
    if (accessKey != null && accessKey.isNotEmpty) {
      query = query.where("accessKey", isEqualTo: accessKey);
    }

    final snapshot = await query.get();

    final data = snapshot.docs
        .map((doc) => QuestionPaperModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    allQuestionPapers.assignAll(data);
    applyFilters();
    isLoading.value = false;
  }

  void applyFilters() {
    final year = selectedYear.value;
    final department = selectedDepartment.value;
    final query = searchQuery.value.trim().toLowerCase();

    if (year == "All" && department == "All" && query.isEmpty) {
      filteredQuestionPapers.assignAll(allQuestionPapers);
      return;
    }

    filteredQuestionPapers.assignAll(
      allQuestionPapers.where((paper) {
        final yearMatch = year == "All" || paper.year == year;
        final departmentMatch =
            department == "All" || paper.department == department;
        final searchMatch =
            query.isEmpty ||
            paper.questionPaperTitle.toLowerCase().contains(query);
        return yearMatch && departmentMatch && searchMatch;
      }).toList(),
    );
  }
}
