import 'package:cloud_firestore/cloud_firestore.dart';

class QuestionPaperModel {
  final String id;
  final String staffName;
  final String department;
  final String semester;
  final String year;
  final String questionPaperTitle;
  final String subjectCode;
  final String? referenceName;
  final String? referenceUrl;
  final String fileName;
  final String fileUrl;
  final String fileType; // pdf | image
  final String? uploadedByUid;
  final String? uploadedByName;
  final String? uploadedByDepartment;
  final String? uploadedByRole;
  final String? uploadedByEmail;
  final String? uploadedByPhone;
  final DateTime? uploadedAt;

  QuestionPaperModel({
    required this.id,
    required this.staffName,
    required this.department,
    required this.semester,
    required this.year,
    required this.questionPaperTitle,
    required this.subjectCode,
    this.referenceName,
    this.referenceUrl,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    this.uploadedByUid,
    this.uploadedByName,
    this.uploadedByDepartment,
    this.uploadedByRole,
    this.uploadedByEmail,
    this.uploadedByPhone,
    this.uploadedAt,
  });

  QuestionPaperModel({
    required this.id,
    required this.staffName,
    required this.department,
    required this.semester,
    required this.year,
    required this.questionPaperTitle,
    required this.subjectCode,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    this.referenceName,
    this.referenceUrl,
    this.uploadedByUid,
    this.uploadedByName,
    this.uploadedByDepartment,
    this.uploadedByRole,
    this.accessKey,
    this.uploadedAt,
  });

  factory QuestionPaperModel.fromFirestore(
    Map<String, dynamic> data,
    String id,
  ) {
    final uploadedAtRaw = data["uploadedAt"];
    DateTime? uploadedAt;
    if (uploadedAtRaw is Timestamp) {
      uploadedAt = uploadedAtRaw.toDate();
    }

    return QuestionPaperModel(
      id: id,
      staffName: data["staffName"] ?? "",
      department: data["department"] ?? "",
      semester: data["semester"] ?? "",
      year: data["year"] ?? "",
      questionPaperTitle: data["questionPaperTitle"] ?? "",
      subjectCode: data["subjectCode"] ?? "",
      referenceName: data["referenceLinkName"],
      referenceUrl: data["referenceLink"],
      fileName: data["file"]?["name"] ?? "",
      fileUrl: data["file"]?["url"] ?? "",
      fileType: data["file"]?["type"] ?? "",
      uploadedByName: data["uploadedByName"],
      uploadedByDepartment: data["uploadedByDepartment"],
      uploadedByUid: data["uploadedByUid"],
      uploadedByRole: data["uploadedByRole"],
      uploadedByEmail: data["uploadedByEmail"],
      uploadedByPhone: data["uploadedByPhone"],
      uploadedAt: uploadedAt,
    );
  }
}
