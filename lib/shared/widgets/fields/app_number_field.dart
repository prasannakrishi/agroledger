import 'package:flutter/material.dart';
import 'app_text_field.dart';

class AppNumberField extends StatelessWidget {
  const AppNumberField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.errorText,
    this.prefixIcon,
    this.allowDecimal = true,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? errorText;
  final IconData? prefixIcon;
  final bool allowDecimal;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      label: label,
      hint: hint,
      errorText: errorText,
      prefixIcon: prefixIcon,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
    );
  }
}
