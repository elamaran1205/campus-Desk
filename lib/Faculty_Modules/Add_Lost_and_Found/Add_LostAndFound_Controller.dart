import 'dart:io';

import 'package:academic_project/Faculty_Modules/HomePage_Modules/Faculty_HomePage.dart';
import 'package:academic_project/Utils/auth_service.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

class AddLostAndFoundController extends GetxController {
  Rx<File?> selectedImage = Rx<File?>(null);
  RxString selectedImageName = "".obs;
  RxBool isUploading = false.obs;

  final FirebaseStorage storage = FirebaseStorage.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthService _auth = Get.find<AuthService>();

  String safe(String value) {
    return value
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_')
        .trim();
  }

  Future<void> addImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.single.path != null) {
      selectedImage.value = File(result.files.single.path!);
      selectedImageName.value = result.files.single.name;
    }
  }

  void removeImage() {
    selectedImage.value = null;
    selectedImageName.value = "";
  }

  Future<void> uploadLostAndFound({
    required String title,
    required String staffName,
    required String description,
    required String reportCentre,
    required String status,
  }) async {
    if (selectedImage.value == null) {
      Get.snackbar("Image Required", "Please add an image");
      return;
    }

    if (isUploading.value) return;
    isUploading.value = true;

    try {
      final safeCentre = safe(reportCentre);
      final safeStaff = safe(staffName);
      final safeFileName = safe(selectedImageName.value);

      final ref = storage.ref().child(
        "lost_and_found/$safeCentre/$safeStaff/$safeFileName",
      );

      final task = await ref.putFile(selectedImage.value!);
      if (task.state != TaskState.success) {
        throw Exception("Image upload failed");
      }

      final downloadUrl = await ref.getDownloadURL();

      await firestore.collection("lost_and_found").add({
        "title": title,
        "staffName": staffName,
        "description": description,
        "reportCentre": reportCentre,
        "status": status,
        "image": {
          "name": selectedImageName.value,
          "url": downloadUrl,
          "type": "image",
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

      removeImage();

      Get.snackbar(
        "Success",
        "Lost & Found Posted Successfully",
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
    removeImage();
    super.onClose();
  }
}
