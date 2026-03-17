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
  });

  factory QuestionPaperModel.fromFirestore(
    Map<String, dynamic> data,
    String id,
  ) {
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
    );
  }
}

