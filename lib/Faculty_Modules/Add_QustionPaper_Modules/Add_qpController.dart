import 'dart:io';

import 'package:academic_project/Faculty_Modules/HomePage_Modules/Faculty_HomePage.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

class AddQuestionPaperController extends GetxController {
  Rx<File?> selectedFile = Rx<File?>(null);
  RxString selectedFileName = "".obs;
  RxString selectedFileType = "".obs; // pdf | image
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

  /// 📎 Pick Image or PDF
  Future<void> addFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final name = result.files.single.name.toLowerCase();

      selectedFile.value = file;
      selectedFileName.value = result.files.single.name;

      if (name.endsWith('.pdf')) {
        selectedFileType.value = "pdf";
      } else {
        selectedFileType.value = "image";
      }
    }
  }

  void removeFile() {
    selectedFile.value = null;
    selectedFileName.value = "";
    selectedFileType.value = "";
  }

  /// 🔥 Upload Question Paper (Image OR PDF)
  Future<void> uploadQuestionPaper({
    required String staffName,
    required String department,
    required String semester,
    required String year,
    required String questionPaperTitle,
    required String subjectCode,
    required String refrenceLinkName,
    required String referenceLink,
  }) async {
    if (selectedFile.value == null) {
      Get.snackbar("File Required", "Please add an image or PDF");
      return;
    }

    if (isUploading.value) return;
    isUploading.value = true;

    try {
      final safeDept = safe(department);
      final safeTitle = safe(questionPaperTitle);
      final safeFileName = safe(selectedFileName.value);

      final ref = storage.ref().child(
        "question_papers/$safeDept/$safeTitle/$safeFileName",
      );

      final task = await ref.putFile(selectedFile.value!);

      if (task.state != TaskState.success) {
        throw Exception("File upload failed");
      }

      final downloadUrl = await ref.getDownloadURL();

      await firestore.collection("question_papers").add({
        "staffName": staffName,
        "department": department,
        "semester": semester,
        "year": year,
        "questionPaperTitle": questionPaperTitle,
        "subjectCode": subjectCode,
        "referenceLinkName": refrenceLinkName.trim().isEmpty
            ? null
            : refrenceLinkName.trim(),
        "referenceLink": referenceLink.trim().isEmpty
            ? null
            : referenceLink.trim(),
        "file": {
          "name": selectedFileName.value,
          "url": downloadUrl,
          "type": selectedFileType.value,
        },
        "uploadedByUid": _auth.currentUid,
        "uploadedByName": _auth.currentName,
        "uploadedByDepartment": _auth.currentDepartment,
        "uploadedByRole": _auth.currentRole,
        "uploadedByEmail": _auth.currentEmail,
        "uploadedByPhone": _auth.currentPhone,
        "createdAt": FieldValue.serverTimestamp(),
        "uploadedAt": FieldValue.serverTimestamp(),
      });

      removeFile();

      Get.snackbar(
        "Success",
        "Question Paper Uploaded Successfully",
        backgroundColor: MyColors.primary,
      );

      await Future.delayed(const Duration(milliseconds: 800));
      Get.off(FacultyHomepage());
    } catch (e) {
      Get.snackbar("Upload Failed", e.toString());
    } finally {
      isUploading.value = false;
    }
  }

  @override
  void onClose() {
    removeFile();
    super.onClose();
  }
}
