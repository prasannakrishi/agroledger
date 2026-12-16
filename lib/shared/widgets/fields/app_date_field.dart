import 'package:flutter/material.dart';
import 'app_text_field.dart';

class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.controller,
    required this.label,
    required this.onTap,
    this.errorText,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: AppTextField(
          controller: controller,
          label: label,
          errorText: errorText,
          prefixIcon: Icons.calendar_today_outlined,
          readOnly: true,
        ),
      ),
    );
  }
}
