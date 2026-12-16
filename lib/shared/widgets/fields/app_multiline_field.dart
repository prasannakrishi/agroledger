import 'package:flutter/material.dart';

class AppMultilineField extends StatelessWidget {
  const AppMultilineField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.errorText,
    this.minLines = 3,
    this.maxLines = 5,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? errorText;
  final int minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        alignLabelWithHint: true,
      ),
    );
  }
}
