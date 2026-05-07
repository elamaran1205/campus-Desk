import 'dart:io';

import 'package:academic_project/Student_Modules/Circulars/Controller_Circulars.dart';
import 'package:academic_project/Student_Modules/Circulars/Model_Circular.dart';
import 'package:academic_project/Student_Modules/Common/file_viewer_page.dart';
import 'package:academic_project/Utils/myColors.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class CircularDetailPage extends StatefulWidget {
  final CircularModel circular;
  final Gradient gradient;

  const CircularDetailPage({
    super.key,
    required this.circular,
    required this.gradient,
  });

  @override
  State<CircularDetailPage> createState() => _CircularDetailPageState();
}

class _CircularDetailPageState extends State<CircularDetailPage> {
  final ControllerCirculars controller = Get.find<ControllerCirculars>();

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
          "Circular Details",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                _infoCard("Title", widget.circular.title),
                _infoCard("Department", widget.circular.department),
                _infoCard("Year", widget.circular.year),
              ],
            ),
            const SizedBox(height: 20),
            _infoCard("Description", widget.circular.description),

            /// Uploader Info
            if (widget.circular.uploadedByName != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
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
                    const SizedBox(height: 6),
                    Text(
                      widget.circular.uploadedByName ?? "",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.circular.uploadedByDepartment != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.circular.uploadedByDepartment!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: MyColors.textSecondary,
                        ),
                      ),
                    ],
                    if (widget.circular.uploadedAt != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        "${widget.circular.uploadedAt!.day}/${widget.circular.uploadedAt!.month}/${widget.circular.uploadedAt!.year}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: MyColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Get.to(
                  () => FileViewerPage(
                    title: widget.circular.fileName.isEmpty
                        ? "Circular"
                        : widget.circular.fileName,
                    url: widget.circular.fileUrl,
                    fileType: widget.circular.fileType,
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: MyColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      "View Circular",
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
                          downloadFile(
                            widget.circular.fileUrl,
                            widget.circular.fileName,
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
                        : "Download Circular",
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

  Future<void> downloadFile(String url, String fileName) async {
    final status = await Permission.storage.request();
    if (!status.isGranted) {
      Get.snackbar("Permission Denied", "Storage permission required");
      return;
    }
    controller.isLoading.value = true;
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
