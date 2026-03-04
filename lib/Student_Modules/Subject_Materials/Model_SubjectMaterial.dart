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
  });

  factory SubjectMaterialModel.fromFirestore(
    Map<String, dynamic> data,
    String id,
  ) {
    return SubjectMaterialModel(
      id: id,
      staffName: data["staffName"] ?? "",
      department: data["department"] ?? "",
      semester: data["semester"] ?? "",
      year: data["year"] ?? "",
      subjectMaterialName: data["subjectMaterialName"] ?? "",
      subjectCode: data["subjectCode"] ?? "",

      // ✅ NULL-SAFE
      referenceName: data["referenceLinkName"],
      referenceUrl: data["referenceLink"],

      // ✅ SAFE MAP ACCESS
      pdfName: data["pdf"]?["name"] ?? "",
      pdfUrl: data["pdf"]?["url"] ?? "",
    );
  }
}
