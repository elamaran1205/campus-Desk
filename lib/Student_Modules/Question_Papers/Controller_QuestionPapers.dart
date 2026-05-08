import 'package:academic_project/Student_Modules/Question_Papers/Model_QuestionPaper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ControllerQuestionPapers extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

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
    final snapshot = await firestore
        .collection("question_papers")
        .orderBy("createdAt", descending: true)
        .get();

    final data = snapshot.docs
        .map((doc) => QuestionPaperModel.fromFirestore(doc.data(), doc.id))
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
