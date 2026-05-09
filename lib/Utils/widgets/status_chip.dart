import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  final String status;
  final double fontSize;

  const StatusChip({
    super.key,
    required this.status,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toLowerCase();
    final (Color bgColor, Color textColor, String label, Widget? icon) = switch (normalized) {
      "lost" => (
        const Color(0xFFFFF3E0),
        const Color(0xFFE65100),
        "Lost",
        null,
      ),
      "found" => (
        const Color(0xFFE8F5E9),
        const Color(0xFF2E7D32),
        "Found",
        null,
      ),
      "claimed" => (
        const Color(0xFFE3F2FD),
        const Color(0xFF1565C0),
        "Claimed",
        null,
      ),
      _ => (
        Colors.grey.shade100,
        Colors.grey.shade700,
        status,
        null,
      ),
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: icon != null ? 3 : 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: normalized == "claimed"
            ? Border.all(color: const Color(0xFF90CAF9))
            : null,
      ),
      child: icon != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const SizedBox(width: 3),
                Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            )
          : Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}
