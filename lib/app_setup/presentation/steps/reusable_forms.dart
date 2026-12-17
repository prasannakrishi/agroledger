import 'package:flutter/material.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

/// Reusable text field component used across wizard steps.
class ReusableTextField extends StatelessWidget {
  final String label;
  final String? hintText;
  final TextInputType keyboardType;
  final bool obscureText;
  final VoidCallback? onTapSuffix;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final String? initialValue;
  final int maxLines;
  final int minLines;

  const ReusableTextField({
    required this.label,
    this.hintText,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.onTapSuffix,
    this.validator,
    this.onChanged,
    this.initialValue,
    this.maxLines = 1,
    this.minLines = 1,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        border: const OutlineInputBorder(),
        suffixIcon: onTapSuffix != null
            ? InkWell(
                onTap: onTapSuffix,
                child: Icon(Icons.clear, size: 20),
              )
            : null,
      ),
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      onChanged: onChanged,
      maxLines: maxLines,
      minLines: minLines,
    );
  }
}

/// Reusable dropdown button form field.
class ReusableDropdownButton extends StatelessWidget {
  final String label;
  final List<DropdownMenuItem<String>> items;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? hintText;

  const ReusableDropdownButton({
    required this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.hintText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        hintText: hintText,
      ),
      child: DropdownButton<String>(
        isExpanded: true,
        underline: const SizedBox(),
        value: value,
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}

/// Reusable choice chip for multi-select.
class ReusableChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final Color selectedColor;

  const ReusableChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.selectedColor = Colors.green,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: selectedColor,
      onSelected: onSelected,
    );
  }
}