class LabManualModel {
  final String id;
  final String staffName;
  final String department;
  final String semester;
  final String year;
  final String labManualName;
  final String subjectCode;
  final String? referenceName;
  final String? referenceUrl;
  final String pdfName;
  final String pdfUrl;

  LabManualModel({
    required this.id,
    required this.staffName,
    required this.department,
    required this.semester,
    required this.year,
    required this.labManualName,
    required this.subjectCode,
    required this.pdfName,
    required this.pdfUrl,
    this.referenceName,
    this.referenceUrl,
  });

  factory LabManualModel.fromFirestore(Map<String, dynamic> data, String id) {
    return LabManualModel(
      id: id,
      staffName: data["staffName"] ?? "",
      department: data["department"] ?? "",
      semester: data["semester"] ?? "",
      year: data["year"] ?? "",
      labManualName: data["labManualName"] ?? "",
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
