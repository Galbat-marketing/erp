import 'package:flutter/material.dart';

import '../../../auth/domain/entities/user_profile.dart';

/// Selector de empleado (cualquier usuario con rol operativo) al que
/// asignar la cita. Recibe la lista ya cargada (ver nota en la pantalla
/// de formulario sobre de dónde sale `employees`).
class EmployeePicker extends StatelessWidget {
  const EmployeePicker({
    required this.employees,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<UserProfile> employees;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selected,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Asignar a'),
      items: employees
          .map(
            (UserProfile e) => DropdownMenuItem<String>(
          value: e.id,
          child: Text('${e.fullName} (${e.role.displayName})'),
        ),
      )
          .toList(),
      onChanged: onChanged,
      validator: (String? v) => v == null ? 'Selecciona un empleado.' : null,
    );
  }
}