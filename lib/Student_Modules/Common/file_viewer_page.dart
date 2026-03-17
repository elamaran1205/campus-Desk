import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:academic_project/Utils/widgets/app_states.dart';

class FileViewerPage extends StatelessWidget {
  final String title;
  final String url;
  final String? fileType; // "pdf" | "image" (optional; inferred if null)

  const FileViewerPage({
    super.key,
    required this.title,
    required this.url,
    this.fileType,
  });

  bool _isPdf() {
    final t = (fileType ?? "").trim().toLowerCase();
    if (t == "pdf") return true;
    if (t == "image") return false;
    final u = url.toLowerCase();
    return u.contains(".pdf") || u.contains("application/pdf");
  }

  @override
  Widget build(BuildContext context) {
    final isPdf = _isPdf();

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
      ),
      body: url.trim().isEmpty
          ? const AnimatedBodySwitcher(
              child: EmptyState(
                icon: Icons.insert_drive_file_outlined,
                title: "No file available",
                subtitle: "This item does not have an attachment.",
              ),
            )
          : isPdf
              ? SfPdfViewer.network(
                  url,
                  canShowScrollHead: true,
                  canShowScrollStatus: true,
                )
              : Center(
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 6,
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text("Failed to load image"),
                      ),
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        final expected = progress.expectedTotalBytes;
                        final loaded = progress.cumulativeBytesLoaded;
                        final value =
                            expected == null ? null : loaded / expected;
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: SizedBox(
                            width: 220,
                            child: LinearProgressIndicator(value: value),
                          ),
                        );
                      },
                    ),
                  ),
                ),
    );
  }
}

