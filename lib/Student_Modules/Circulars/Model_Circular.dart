import 'package:cloud_firestore/cloud_firestore.dart';

class CircularModel {
  final String id;
  final String title;
  final String description;
  final String department;
  final String year;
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

  CircularModel({
    required this.id,
    required this.title,
    required this.description,
    required this.department,
    required this.year,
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

  factory CircularModel.fromFirestore(Map<String, dynamic> data, String id) {
    final uploadedAtRaw = data["uploadedAt"];
    DateTime? uploadedAt;
    if (uploadedAtRaw is Timestamp) {
      uploadedAt = uploadedAtRaw.toDate();
    }

    return CircularModel(
      id: id,
      title: data["title"] ?? "",
      description: data["description"] ?? "",
      department: data["department"] ?? "",
      year: data["year"] ?? "",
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
