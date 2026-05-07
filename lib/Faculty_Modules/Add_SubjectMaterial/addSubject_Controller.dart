import 'dart:io';
import 'package:academic_project/Faculty_Modules/HomePage_Modules/Faculty_HomePage.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

class AddSubjectMaterialController extends GetxController {
  Rx<File?> selectedPdf = Rx<File?>(null);
  RxString selectedPdfName = "".obs;
  RxBool isUploading = false.obs;

  final FirebaseStorage storage = FirebaseStorage.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

  // 🔒 sanitize path values
  String safe(String value) {
    return value
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_')
        .trim();
  }

  /// Pick single PDF
  Future<void> addPdf() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      selectedPdf.value = File(result.files.single.path!);
      selectedPdfName.value = result.files.single.name;
    }
  }

  void removePdf() {
    selectedPdf.value = null;
    selectedPdfName.value = "";
  }

  /// 🔥 Upload Lab Manual (Single PDF)
  Future<void> uploadSubjectMaterial({
    required String staffName,
    required String department,
    required String semester,
    required String year,
    required String subjectMaterialName,
    required String subjectCode,
    required String refrenceLinkName,
    required String referenceLink,
  }) async {
    if (selectedPdf.value == null) {
      Get.snackbar("PDF Required", "Please add a PDF");
      return;
    }

    if (isUploading.value) return;
    isUploading.value = true;

    try {
      final safeDept = safe(department);
      final safeMaterial = safe(subjectMaterialName);
      final safeFileName = safe(selectedPdfName.value);

      final ref = storage.ref().child(
        "subject_materials/$safeDept/$safeMaterial/$safeFileName",
      );

      final task = await ref.putFile(selectedPdf.value!);

      if (task.state != TaskState.success) {
        throw Exception("PDF upload failed");
      }

      final downloadUrl = await ref.getDownloadURL();

      await firestore.collection("subject_material").add({
        "staffName": staffName,
        "department": department,
        "semester": semester,
        "year": year,
        "subjectMaterialName": subjectMaterialName,
        "subjectCode": subjectCode,
        "referenceLinkName": refrenceLinkName.trim().isEmpty
            ? null
            : refrenceLinkName.trim(),
        "referenceLink": referenceLink.trim().isEmpty
            ? null
            : referenceLink.trim(),
        "pdf": {"name": selectedPdfName.value, "url": downloadUrl},
        "uploadedByUid": _auth.currentUid,
        "uploadedByName": _auth.currentName,
        "uploadedByDepartment": _auth.currentDepartment,
        "uploadedByRole": _auth.currentRole,
        "uploadedByEmail": _auth.currentEmail,
        "uploadedByPhone": _auth.currentPhone,
        "createdAt": FieldValue.serverTimestamp(),
        "uploadedAt": FieldValue.serverTimestamp(),
      });

      selectedPdf.value = null;
      selectedPdfName.value = "";

      Get.snackbar(
        "Success",
        "Subject Material Uploaded Successfully",
        backgroundColor: MyColors.primary,
      );

      Get.off(FacultyHomepage());
    } catch (e) {
      Get.snackbar("Upload Failed", e.toString());
    } finally {
      isUploading.value = false;
    }
  }

  @override
  void onClose() {
    selectedPdf.value = null;
    selectedPdfName.value = "";
    super.onClose();
  }
}
