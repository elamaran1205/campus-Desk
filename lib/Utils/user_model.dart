import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phoneNumber;
  final String role; // admin | faculty | student
  final String department;
  final String? designation;
  final String? year;
  final String? batch;
  final String? createdBy; // Who created this account (admin for faculty, faculty for student)
  final String? createdByFacultyUid; // Faculty UID who created this student account
  final DateTime? createdAt;
  final String? profileImageUrl;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.department,
    this.designation,
    this.year,
    this.batch,
    this.createdBy,
    this.createdByFacultyUid,
    this.createdAt,
    this.profileImageUrl,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    final createdAtRaw = data["createdAt"];
    DateTime? createdAt;
    if (createdAtRaw is Timestamp) {
      createdAt = createdAtRaw.toDate();
    }

    return UserModel(
      uid: uid,
      name: data["name"] ?? "",
      email: data["email"] ?? "",
      phoneNumber: data["phoneNumber"] ?? "",
      role: data["role"] ?? "",
      department: data["department"] ?? "",
      designation: data["designation"],
      year: data["year"],
      batch: data["batch"],
      createdBy: data["createdBy"],
      createdByFacultyUid: data["createdByFacultyUid"],
      createdAt: createdAt,
      profileImageUrl: data["profileImageUrl"],
    );
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? phoneNumber,
    String? department,
    String? designation,
    String? year,
    String? batch,
    String? profileImageUrl,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      year: year ?? this.year,
      batch: batch ?? this.batch,
      createdBy: createdBy,
      createdByFacultyUid: createdByFacultyUid,
      createdAt: createdAt,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      "uid": uid,
      "name": name,
      "email": email,
      "phoneNumber": phoneNumber,
      "role": role,
      "department": department,
      "designation": designation,
      "year": year,
      "batch": batch,
      "createdBy": createdBy,
      "createdByFacultyUid": createdByFacultyUid,
      "createdAt": FieldValue.serverTimestamp(),
      "profileImageUrl": profileImageUrl,
    };
  }
}
