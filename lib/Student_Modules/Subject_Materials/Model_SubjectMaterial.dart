import 'package:cloud_firestore/cloud_firestore.dart';

class SubjectMaterialModel {
  final String id;
  final String staffName;
  final String department;
  final String semester;
  final String year;
  final String subjectMaterialName;
  final String subjectCode;
  final String? referenceName;
  final String? referenceUrl;
  final String pdfName;
  final String pdfUrl;
  final String? uploadedByUid;
  final String? uploadedByName;
  final String? uploadedByDepartment;
  final String? uploadedByRole;
  final String? uploadedByEmail;
  final String? uploadedByPhone;
  final DateTime? uploadedAt;

  SubjectMaterialModel({
    required this.id,
    required this.staffName,
    required this.department,
    required this.semester,
    required this.year,
    required this.subjectMaterialName,
    required this.subjectCode,
    required this.pdfName,
    required this.pdfUrl,
    this.referenceName,
    this.referenceUrl,
    this.uploadedByUid,
    this.uploadedByName,
    this.uploadedByDepartment,
    this.uploadedByRole,
    this.uploadedByEmail,
    this.uploadedByPhone,
    this.uploadedAt,
  });

  factory SubjectMaterialModel.fromFirestore(
    Map<String, dynamic> data,
    String id,
  ) {
    final uploadedAtRaw = data["uploadedAt"];
    DateTime? uploadedAt;
    if (uploadedAtRaw is Timestamp) {
      uploadedAt = uploadedAtRaw.toDate();
    }

    return SubjectMaterialModel(
      id: id,
      staffName: data["staffName"] ?? "",
      department: data["department"] ?? "",
      semester: data["semester"] ?? "",
      year: data["year"] ?? "",
      subjectMaterialName: data["subjectMaterialName"] ?? "",
      subjectCode: data["subjectCode"] ?? "",
      referenceName: data["referenceLinkName"],
      referenceUrl: data["referenceLink"],
      pdfName: data["pdf"]?["name"] ?? "",
      pdfUrl: data["pdf"]?["url"] ?? "",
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
