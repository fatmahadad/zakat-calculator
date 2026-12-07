import 'package:flutter/material.dart';

/// A money field: numeric keyboard, optional unit suffix, no validation noise.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.label,
    required this.controller,
    this.suffix,
    this.helper,
  });

  final String label;
  final TextEditingController controller;
  final String? suffix;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        suffixText: suffix,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }
}

/// Reads a field as a number, treating empty or broken input as zero.
double parseAmount(String raw) {
  final String cleaned = raw.replaceAll(',', '').trim();
  if (cleaned.isEmpty) return 0;
  return double.tryParse(cleaned) ?? 0;
}
