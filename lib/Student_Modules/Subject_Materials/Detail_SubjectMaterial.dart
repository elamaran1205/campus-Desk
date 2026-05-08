import 'dart:io';

import 'package:academic_project/Student_Modules/Subject_Materials/Controller_SubjectMaterial.dart';
import 'package:academic_project/Student_Modules/Subject_Materials/Model_SubjectMaterial.dart';
import 'package:academic_project/Student_Modules/Common/file_viewer_page.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:academic_project/Utils/widgets/favorite_button.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

class SubjectMaterialDetailPage extends StatefulWidget {
  final SubjectMaterialModel manual;
  final Gradient gradient;

  const SubjectMaterialDetailPage({
    super.key,
    required this.manual,
    required this.gradient,
  });

  @override
  State<SubjectMaterialDetailPage> createState() =>
      _SubjectMaterialDetailPageState();
}

class _SubjectMaterialDetailPageState extends State<SubjectMaterialDetailPage> {
  final ControllerSubjectmaterial controller =
      Get.find<ControllerSubjectmaterial>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: widget.gradient),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Subject Material Details",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          FavoriteButton(
            resourceId: widget.manual.id,
            resourceType: "subject_material",
            title: widget.manual.subjectMaterialName,
            fileUrl: widget.manual.pdfUrl,
            department: widget.manual.department,
            uploadedByName: widget.manual.uploadedByName,
            iconSize: 22,
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🧾 DETAILS CARD
            Column(
              children: [
                _infoCard(
                  "Subject Material Name",
                  widget.manual.subjectMaterialName,
                ),
                _infoCard("Subject Code", widget.manual.subjectCode),
                _infoCard("Department", widget.manual.department),
                _infoCard("Year", widget.manual.year),
                _infoCard("Staff Name", widget.manual.staffName),
              ],
            ),

            const SizedBox(height: 20),

            /// 🔗 REFERENCE
            if (widget.manual.referenceUrl != null &&
                widget.manual.referenceUrl!.isNotEmpty)
              _referenceCard(
                widget.manual.referenceName ?? "Reference Link",
                widget.manual.referenceUrl!,
              ),

            /// Uploader Info
            if (widget.manual.uploadedByName != null)
              _uploaderCard(
                name: widget.manual.uploadedByName!,
                department: widget.manual.uploadedByDepartment,
                email: widget.manual.uploadedByEmail,
                phone: widget.manual.uploadedByPhone,
                date: widget.manual.uploadedAt,
              ),

            const SizedBox(height: 32),

            /// 👁️ VIEW BUTTON
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Get.to(
                  () => FileViewerPage(
                    title: widget.manual.pdfName.isEmpty
                        ? "Subject Material"
                        : widget.manual.pdfName,
                    url: widget.manual.pdfUrl,
                    fileType: "pdf",
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(2), // border thickness
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: MyColors.background, // inside color
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      "View Material",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            /// ⬇️ DOWNLOAD BUTTON
            Obx(
              () => Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ElevatedButton.icon(
                  onPressed: controller.isLoading.value
                      ? null
                      : () async {
                          final hasPermission =
                              await requestStoragePermission();
                          if (!hasPermission) {
                            Get.snackbar(
                              "Permission Denied",
                              "Storage permission required",
                            );
                            return;
                          }
                          downloadPdf(
                            widget.manual.pdfUrl,
                            widget.manual.pdfName,
                          );
                        },
                  icon: controller.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 70,
                          child: LinearProgressIndicator(
                            color: MyColors.primary,
                          ),
                        )
                      : const Icon(Icons.download, color: Colors.white),
                  label: Text(
                    controller.isLoading.value
                        ? "Downloading..."
                        : "Download Subject Material",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0.4,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Simple info card (auto-wraps long text)
  Widget _infoCard(String title, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MyColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withValues(alpha: 0.5),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          SelectableText(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  /// 🔗 Reference card
  Widget _referenceCard(String name, String url) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: MyColors.surface1,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: const Icon(Icons.link),
        title: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(url, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.open_in_new),
        onTap: () => _openUrl(url),
      ),
    );
  }

  /// 👤 Uploader info card
  Widget _uploaderCard({
    required String name,
    String? department,
    String? email,
    String? phone,
    DateTime? date,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MyColors.surface1,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Uploaded by",
            style: TextStyle(
              fontSize: 12,
              color: MyColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          if (department != null) ...[
            const SizedBox(height: 4),
            Text(department, style: const TextStyle(fontSize: 12, color: MyColors.textSecondary)),
          ],
          if (email != null && email.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.email_outlined, size: 12, color: MyColors.textSecondary),
                const SizedBox(width: 4),
                Expanded(child: Text(email, style: const TextStyle(fontSize: 12, color: MyColors.textSecondary))),
              ],
            ),
          ],
          if (phone != null && phone.isNotEmpty) ...[
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.phone_outlined, size: 12, color: MyColors.textSecondary),
                const SizedBox(width: 4),
                Text(phone, style: const TextStyle(fontSize: 12, color: MyColors.textSecondary)),
              ],
            ),
          ],
          if (date != null) ...[
            const SizedBox(height: 2),
            Text(
              "${date.day}/${date.month}/${date.year}",
              style: const TextStyle(fontSize: 12, color: MyColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  /// Open URL
  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception("Could not open $url");
    }
  }

  Future<void> downloadPdf(String url, String fileName) async {
    // Request permission (needed for Android < 11)
    final status = await Permission.storage.request();
    if (!status.isGranted) {
      Get.snackbar("Permission Denied", "Storage permission required");
      return;
    }
    controller.isLoading.value = true;
    // Public Downloads folder
    final dir = Directory('/storage/emulated/0/Download');
    final filePath = "${dir.path}/$fileName";

    try {
      final dio = Dio();
      await dio.download(url, filePath);

      Get.snackbar(
        "Downloaded",
        "Saved to Downloads folder",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar("Error", "Download failed");
    } finally {
      controller.isLoading.value = false;
    }
  }

  Future<bool> requestStoragePermission() async {
    if (await Permission.manageExternalStorage.isGranted) {
      return true;
    }

    final result = await Permission.manageExternalStorage.request();
    return result.isGranted;
  }
}
