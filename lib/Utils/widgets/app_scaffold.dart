import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {
  final String? title;
  final Widget body;
  final Gradient? headerGradient;
  final List<Widget>? actions;
  final Widget? drawer;

  const AppScaffold({
    super.key,
    this.title,
    required this.body,
    this.headerGradient,
    this.actions,
    this.drawer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: drawer,
      appBar: AppBar(
        title: title == null ? null : Text(title!),
        actions: actions,
        backgroundColor: headerGradient == null ? null : Colors.transparent,
        flexibleSpace: headerGradient == null
            ? null
            : Container(decoration: BoxDecoration(gradient: headerGradient)),
        foregroundColor: headerGradient == null ? null : Colors.white,
      ),
      body: SafeArea(child: body),
    );
  }
}

