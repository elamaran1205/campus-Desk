import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';

class MtProg2Output extends StatefulWidget {
  final Gradient gradient;

  const MtProg2Output({super.key, required this.gradient});

  @override
  State<MtProg2Output> createState() => _MtProg2OutputState();
}

class _MtProg2OutputState extends State<MtProg2Output> {
  final TextEditingController num1 = TextEditingController();
  final TextEditingController num2 = TextEditingController();

  double? result;

  double sum(int a, int b) {
    return (a + b).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: widget.gradient),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: MyColors.background),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          "Program 2",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: MyColors.background,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Title
            Container(
              height: 45,
              width: double.infinity,

              color: Colors.brown,

              child: const Center(
                child: Text(
                  "Add Numbers",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // First Number
            Row(
              children: [
                const Expanded(flex: 2, child: Text("First Number:")),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: num1,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Second Number
            Row(
              children: [
                const Expanded(flex: 2, child: Text("Second Number:")),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: num2,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ADD button
            InkWell(
              onTap: () {
                final a = int.tryParse(num1.text);
                final b = int.tryParse(num2.text);

                if (a != null && b != null) {
                  setState(() {
                    result = sum(a, b);
                  });
                }
              },
              child: Container(
                height: 40,
                width: 120,
                decoration: BoxDecoration(
                  color: MyColors.surface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Center(child: Text("ADD")),
              ),
            ),

            const SizedBox(height: 20),

            // OUTPUT TEXT
            if (result != null)
              Text(
                result.toString(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
