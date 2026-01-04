import 'package:flutter/material.dart';
import '../../Utils/myColors.dart';

class OutputButtonWidget extends StatelessWidget {
  final String? outputText;
  final VoidCallback onRunTap;
  final Gradient gradient;

  const OutputButtonWidget({
    super.key,
    this.outputText,
    required this.gradient,
    required this.onRunTap,
  });

  bool get hasOutput => outputText != null && outputText!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onRunTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: hasOutput
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            // LEFT SIDE
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, // 🔥 key
                children: [
                  const Text(
                    "Output",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: MyColors.background,
                    ),
                  ),

                  // Show only if output exists
                  if (hasOutput) ...[
                    const SizedBox(height: 8),
                    Text(
                      outputText!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: MyColors.background,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 12),

            // RUN ICON
            Icon(Icons.play_circle_fill, size: 32, color: MyColors.background),
          ],
        ),
      ),
    );
  }
}
