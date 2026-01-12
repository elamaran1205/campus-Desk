import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

class AddSubjectMaterialController extends GetxController {
  RxList<File> pdfFiles = <File>[].obs;
  RxList<String> pdfNames = <String>[].obs;

  Future<void> addPdf() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      pdfFiles.add(File(result.files.single.path!));
      pdfNames.add(result.files.single.name);
    }
  }

  void removePdf(int index) {
    pdfFiles.removeAt(index);
    pdfNames.removeAt(index);
  }

  bool validatePdfs() => pdfFiles.isNotEmpty;
}
