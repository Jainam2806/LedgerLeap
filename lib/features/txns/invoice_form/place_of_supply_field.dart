import 'package:flutter/material.dart';

import '../../../core/constants/state_codes.dart';

/// State-code dropdown driving inter/intra-state GST determination.
class PlaceOfSupplyField extends StatelessWidget {
  const PlaceOfSupplyField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value != null && StateCodes.isValid(value!) ? value : null,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Place of supply'),
      items: [
        for (final e in StateCodes.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
