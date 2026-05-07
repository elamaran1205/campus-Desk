import 'package:cloud_firestore/cloud_firestore.dart';

class LostAndFoundModel {
  final String id;
  final String staffName;
  final String description;
  final String reportCentre;
  final String imageName;
  final String imageUrl;
  final DateTime? createdAt;
  final String? uploadedByUid;
  final String? uploadedByName;
  final String? uploadedByDepartment;
  final String? uploadedByRole;
  final String? uploadedByEmail;
  final String? uploadedByPhone;
  final DateTime? uploadedAt;

  LostAndFoundModel({
    required this.id,
    required this.staffName,
    required this.description,
    required this.reportCentre,
    required this.imageName,
    required this.imageUrl,
    required this.createdAt,
    this.uploadedByUid,
    this.uploadedByName,
    this.uploadedByDepartment,
    this.uploadedByRole,
    this.uploadedByEmail,
    this.uploadedByPhone,
    this.uploadedAt,
  });

  LostAndFoundModel({
    required this.id,
    required this.staffName,
    required this.description,
    required this.reportCentre,
    required this.imageName,
    required this.imageUrl,
    required this.createdAt,
    this.uploadedByUid,
    this.uploadedByName,
    this.uploadedByDepartment,
    this.uploadedByRole,
    this.accessKey,
    this.uploadedAt,
  });

  factory LostAndFoundModel.fromFirestore(
    Map<String, dynamic> data,
    String id,
  ) {
    final createdAtRaw = data["createdAt"];
    DateTime? createdAt;
    if (createdAtRaw is Timestamp) {
      createdAt = createdAtRaw.toDate();
    }

    final uploadedAtRaw = data["uploadedAt"];
    DateTime? uploadedAt;
    if (uploadedAtRaw is Timestamp) {
      uploadedAt = uploadedAtRaw.toDate();
    }

    return LostAndFoundModel(
      id: id,
      staffName: data["staffName"] ?? "",
      description: data["description"] ?? "",
      reportCentre: data["reportCentre"] ?? "",
      imageName: data["image"]?["name"] ?? "",
      imageUrl: data["image"]?["url"] ?? "",
      createdAt: createdAt,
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
