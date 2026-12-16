import 'package:flutter/material.dart';
import 'app_number_field.dart';

class AppCurrencyField extends StatelessWidget {
  const AppCurrencyField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.errorText,
    this.currencySymbol = 'Rs.',
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? errorText;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    return AppNumberField(
      controller: controller,
      label: label,
      hint: hint,
      errorText: errorText,
      prefixIcon: Icons.payments_outlined,
    );
  }
}
