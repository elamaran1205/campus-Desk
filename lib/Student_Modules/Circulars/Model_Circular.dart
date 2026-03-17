class CircularModel {
  final String id;
  final String title;
  final String description;
  final String department;
  final String year;
  final String fileName;
  final String fileUrl;
  final String fileType; // pdf | image

  CircularModel({
    required this.id,
    required this.title,
    required this.description,
    required this.department,
    required this.year,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
  });

  factory CircularModel.fromFirestore(
    Map<String, dynamic> data,
    String id,
  ) {
    return CircularModel(
      id: id,
      title: data["title"] ?? "",
      description: data["description"] ?? "",
      department: data["department"] ?? "",
      year: data["year"] ?? "",
      fileName: data["file"]?["name"] ?? "",
      fileUrl: data["file"]?["url"] ?? "",
      fileType: data["file"]?["type"] ?? "",
    );
  }
}

