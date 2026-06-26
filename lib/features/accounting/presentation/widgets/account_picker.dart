import 'package:flutter/material.dart';

import '../../domain/entities/account.dart';

class AccountPicker extends StatelessWidget {
  const AccountPicker({
    required this.accounts,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<Account> accounts;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selected,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Cuenta contable'),
      items: accounts
          .map(
            (Account a) => DropdownMenuItem<String>(
          value: a.id,
          child: Text(a.displayLabel, overflow: TextOverflow.ellipsis),
        ),
      )
          .toList(),
      onChanged: onChanged,
      validator: (String? value) =>
      value == null ? 'Selecciona una cuenta.' : null,
    );
  }
}