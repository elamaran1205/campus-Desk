import 'package:academic_project/Student_Modules/Circulars/Model_Circular.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ControllerCirculars extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

  RxList<CircularModel> allCirculars = <CircularModel>[].obs;
  RxList<CircularModel> filteredCirculars = <CircularModel>[].obs;

  RxString selectedYear = "All".obs;
  RxString selectedDepartment = "All".obs;
  RxString searchQuery = "".obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    fetchCirculars();
    super.onInit();
  }

  Future<void> fetchCirculars() async {
    isLoading.value = true;
    final snapshot = await firestore
        .collection("circulars")
        .orderBy("createdAt", descending: true)
        .get();

    final data = snapshot.docs
        .map((doc) => CircularModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
        .toList();

    allCirculars.assignAll(data);
    applyFilters();
    isLoading.value = false;
  }

  void applyFilters() {
    final year = selectedYear.value;
    final department = selectedDepartment.value;
    final query = searchQuery.value.trim().toLowerCase();

    if (year == "All" && department == "All" && query.isEmpty) {
      filteredCirculars.assignAll(allCirculars);
      return;
    }

    filteredCirculars.assignAll(
      allCirculars.where((c) {
        final yearMatch = year == "All" || c.year == year;
        final departmentMatch =
            department == "All" || c.department == department;
        final searchMatch =
            query.isEmpty || c.title.toLowerCase().contains(query);
        return yearMatch && departmentMatch && searchMatch;
      }).toList(),
    );
  }
}
