import 'package:cloud_firestore/cloud_firestore.dart';

class LostAndFoundModel {
  final String id;
  final String staffName;
  final String description;
  final String reportCentre;
  final String imageName;
  final String imageUrl;
  final DateTime? createdAt;

  LostAndFoundModel({
    required this.id,
    required this.staffName,
    required this.description,
    required this.reportCentre,
    required this.imageName,
    required this.imageUrl,
    required this.createdAt,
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

    return LostAndFoundModel(
      id: id,
      staffName: data["staffName"] ?? "",
      description: data["description"] ?? "",
      reportCentre: data["reportCentre"] ?? "",
      imageName: data["image"]?["name"] ?? "",
      imageUrl: data["image"]?["url"] ?? "",
      createdAt: createdAt,
    );
  }
}

