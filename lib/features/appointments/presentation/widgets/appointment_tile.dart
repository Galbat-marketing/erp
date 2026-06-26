import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/appointment.dart';
import 'appointment_status_chip.dart';

class AppointmentTile extends StatelessWidget {
  const AppointmentTile({required this.appointment, super.key, this.onTap});

  final Appointment appointment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final DateFormat timeFormat = DateFormat('HH:mm');
    final ThemeData theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        onTap: onTap,
        leading: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(timeFormat.format(appointment.startTime), style: theme.textTheme.titleMedium),
            Text(timeFormat.format(appointment.endTime), style: theme.textTheme.bodyMedium),
          ],
        ),
        title: Text(appointment.title),
        subtitle: Text(
          <String?>[appointment.customerName, appointment.assignedToName, appointment.location]
              .where((String? s) => s != null && s.isNotEmpty)
              .join(' · '),
        ),
        trailing: AppointmentStatusChip(status: appointment.status),
      ),
    );
  }
}