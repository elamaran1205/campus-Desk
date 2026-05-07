import 'package:academic_project/Student_Modules/Lab_Manuals/labManual_model.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class LabManualStudentController extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

  RxList<LabManualModel> allLabManuals = <LabManualModel>[].obs;
  RxList<LabManualModel> filteredLabManuals = <LabManualModel>[].obs;

  RxString selectedYear = "All".obs;
  RxString selectedDepartment = "All".obs;
  RxString searchQuery = "".obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    fetchLabManuals();
    super.onInit();
  }

  Future<void> fetchLabManuals() async {
    isLoading.value = true;
    final snapshot = await firestore
        .collection("lab_manuals")
        .orderBy("createdAt", descending: true)
        .get();

    final data = snapshot.docs
        .map((doc) => LabManualModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    allLabManuals.assignAll(data);
    applyFilters();
    isLoading.value = false;
  }

  void applyFilters() {
    final year = selectedYear.value;
    final department = selectedDepartment.value;
    final query = searchQuery.value.trim().toLowerCase();

    // If no filters, return all
    if (year == "All" && department == "All" && query.isEmpty) {
      filteredLabManuals.assignAll(allLabManuals);
      return;
    }

    filteredLabManuals.assignAll(
      allLabManuals.where((manual) {
        final yearMatch = year == "All" || manual.year == year;

        final departmentMatch =
            department == "All" || manual.department == department;

        final searchMatch =
            query.isEmpty || manual.labManualName.toLowerCase().contains(query);

        return yearMatch && departmentMatch && searchMatch;
      }).toList(),
    );
  }
}
