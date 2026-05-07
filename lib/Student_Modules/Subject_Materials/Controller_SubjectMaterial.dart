import 'package:academic_project/Student_Modules/Subject_Materials/Model_SubjectMaterial.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ControllerSubjectmaterial extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

  RxList<SubjectMaterialModel> allSubjectMaterials =
      <SubjectMaterialModel>[].obs;
  RxList<SubjectMaterialModel> filteredSubjectMaterials =
      <SubjectMaterialModel>[].obs;

  RxString selectedYear = "All".obs;
  RxString selectedDepartment = "All".obs;
  RxString searchQuery = "".obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    fetchSubjectMaterial();
    super.onInit();
  }

  Future<void> fetchSubjectMaterial() async {
    isLoading.value = true;
    final snapshot = await firestore
        .collection("subject_material")
        .orderBy("createdAt", descending: true)
        .get();

    final data = snapshot.docs
        .map((doc) => SubjectMaterialModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    allSubjectMaterials.assignAll(data);
    applyFilters();
    isLoading.value = false;
  }

  void applyFilters() {
    final year = selectedYear.value;
    final department = selectedDepartment.value;
    final query = searchQuery.value.trim().toLowerCase();

    // If no filters, return all
    if (year == "All" && department == "All" && query.isEmpty) {
      filteredSubjectMaterials.assignAll(allSubjectMaterials);
      return;
    }

    filteredSubjectMaterials.assignAll(
      allSubjectMaterials.where((manual) {
        final yearMatch = year == "All" || manual.year == year;

        final departmentMatch =
            department == "All" || manual.department == department;

        final searchMatch =
            query.isEmpty ||
            manual.subjectMaterialName.toLowerCase().contains(query);

        return yearMatch && departmentMatch && searchMatch;
      }).toList(),
    );
  }
}
