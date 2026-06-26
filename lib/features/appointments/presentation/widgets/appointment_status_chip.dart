import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/appointment_status.dart';

class AppointmentStatusChip extends StatelessWidget {
  const AppointmentStatusChip({required this.status, super.key});

  final AppointmentStatus status;

  Color get _color {
    switch (status) {
      case AppointmentStatus.programada:
        return AppColors.info;
      case AppointmentStatus.confirmada:
        return AppColors.success;
      case AppointmentStatus.completada:
        return AppColors.neutralChart;
      case AppointmentStatus.cancelada:
        return AppColors.error;
      case AppointmentStatus.noAsistio:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(status.displayName, style: const TextStyle(fontSize: 11)),
      backgroundColor: _color.withValues(alpha: 0.15),
      labelStyle: TextStyle(color: _color, fontWeight: FontWeight.w600),
      visualDensity: VisualDensity.compact,
    );
  }
}