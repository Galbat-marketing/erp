import 'package:flutter/material.dart';

import '../../domain/entities/currency.dart';

class CurrencySelector extends StatelessWidget {
  const CurrencySelector({
    required this.currencies,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<Currency> currencies;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: selected,
      decoration: const InputDecoration(labelText: 'Moneda'),
      items: currencies
          .map(
            (Currency c) => DropdownMenuItem<String>(
          value: c.code,
          child: Text('${c.code} · ${c.name}${c.isBase ? ' (base)' : ''}'),
        ),
      )
          .toList(),
      onChanged: onChanged,
      validator: (String? value) =>
      value == null ? 'Selecciona una moneda.' : null,
    );
  }
}