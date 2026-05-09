import 'package:flutter/material.dart';

class YearPickerField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool isRequired;

  const YearPickerField({
    super.key,
    required this.controller,
    this.hint = "Year",
    this.icon = Icons.calendar_today,
    this.isRequired = true,
  });

  void _showYearPicker(BuildContext context) {
    final now = DateTime.now();
    final currentYear = now.year;
    final List<int> years = List.generate(35, (i) => currentYear - 5 + i);

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Select Year",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF283593),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 280,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.2,
                  ),
                  itemCount: years.length,
                  itemBuilder: (context, index) {
                    final year = years[index];
                    final isSelected = controller.text == year.toString();
                    return Material(
                      color: isSelected
                          ? const Color(0xFF283593)
                          : const Color(0xFFF1F3F6),
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          controller.text = year.toString();
                          Navigator.pop(ctx);
                        },
                        child: Center(
                          child: Text(
                            year.toString(),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight:
                                  isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF1C1C1C),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      onTap: () => _showYearPicker(context),
      validator: (value) {
        if (isRequired && (value == null || value.trim().isEmpty)) {
          return "Required";
        }
        return null;
      },
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
        labelText: hint,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
