import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../money/money.dart';

/// Rupee text field that yields integer paise. Accepts "1234.56".
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.enabled = true,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<int>? onChanged;
  final bool enabled;

  /// Parses controller text to paise (0 when empty/invalid).
  static int parsePaise(String text) {
    final cleaned = text.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return 0;
    final value = double.tryParse(cleaned);
    if (value == null) return 0;
    return Money.fromRupees(value).paise;
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
      ],
      decoration: InputDecoration(labelText: label, prefixText: '₹ '),
      onChanged: (text) => onChanged?.call(parsePaise(text)),
    );
  }
}
