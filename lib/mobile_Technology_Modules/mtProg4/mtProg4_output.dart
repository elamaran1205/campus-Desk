import 'package:academic_project/Utils/myColors.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class MtProg4Output extends StatefulWidget {
  final Gradient gradient;
  const MtProg4Output({super.key, required this.gradient});

  @override
  State<MtProg4Output> createState() => _MtProg4OutputState();
}

class _MtProg4OutputState extends State<MtProg4Output> {
  bool pizza = false;
  bool coffee = false;
  bool burger = false;

  void placeOrder() {
    int total = 0;
    String items = "";

    if (pizza) {
      total += 100;
      items += "Pizza (₹100)\n";
    }
    if (coffee) {
      total += 50;
      items += "Coffee (₹50)\n";
    }
    if (burger) {
      total += 120;
      items += "Burger (₹120)\n";
    }

    if (items.isEmpty) {
      Fluttertoast.showToast(msg: "No items selected");
      return;
    }

    Fluttertoast.showToast(
      msg: "$items\nTotal: ₹$total",
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
    );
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
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Program 4",
          style: TextStyle(
            color: MyColors.background,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CheckboxListTile(
              title: const Text("Pizza - ₹100"),
              value: pizza,
              onChanged: (v) => setState(() => pizza = v!),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              title: const Text("Coffee - ₹50"),
              value: coffee,
              onChanged: (v) => setState(() => coffee = v!),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              title: const Text("Burger - ₹120"),
              value: burger,
              onChanged: (v) => setState(() => burger = v!),
              controlAffinity: ListTileControlAffinity.leading,
            ),

            const SizedBox(height: 24),

            InkWell(
              onTap: placeOrder,
              child: Container(
                height: 45,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: MyColors.textSecondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    "ORDER",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
}
