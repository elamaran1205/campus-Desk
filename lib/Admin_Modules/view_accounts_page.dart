import 'package:flutter/material.dart';

class ViewAccountsPage extends StatelessWidget {
  final String role;

  const ViewAccountsPage({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          role == "faculty" ? "Faculty Accounts" : "Student Accounts",
        ),
      ),
      body: const Center(
        child: Text("Account listing - coming soon"),
      ),
    );
  }
}
