import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/appointment_status.dart';
import '../providers/appointments_providers.dart';
import '../widgets/appointment_status_chip.dart';

class AppointmentDetailScreen extends ConsumerWidget {
  const AppointmentDetailScreen({required this.appointmentId, super.key});

  final String appointmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Appointment> appointmentAsync =
    ref.watch(appointmentDetailProvider(appointmentId));
    final AsyncValue<void> actionsState = ref.watch(appointmentActionsControllerProvider);
    final DateFormat dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de cita')),
      body: appointmentAsync.when(
        loading: () => const LoadingIndicator(),
        error: (Object error, StackTrace stackTrace) => ErrorView(
          message: 'No se pudo cargar la cita.',
          onRetry: () => ref.invalidate(appointmentDetailProvider(appointmentId)),
        ),
        data: (Appointment appt) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Text(appt.title, style: Theme.of(context).textTheme.headlineMedium),
                ),
                AppointmentStatusChip(status: appt.status),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              leading: const Icon(Icons.schedule_outlined),
              title: const Text('Horario'),
              subtitle: Text(
                '${dateTimeFormat.format(appt.startTime)} - ${DateFormat('HH:mm').format(appt.endTime)}',
              ),
            ),
            if (appt.customerName != null)
              ListTile(
                leading: const Icon(Icons.person_outline_rounded),
                title: const Text('Cliente'),
                subtitle: Text(appt.customerName!),
              ),
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: const Text('Asignado a'),
              subtitle: Text(appt.assignedToName ?? appt.assignedTo),
            ),
            if (appt.location != null)
              ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: const Text('Ubicación'),
                subtitle: Text(appt.location!),
              ),
            if (appt.description != null)
              ListTile(
                leading: const Icon(Icons.notes_outlined),
                title: const Text('Descripción'),
                subtitle: Text(appt.description!),
              ),
            const SizedBox(height: AppSpacing.lg),
            if (appt.status.isActive) ...<Widget>[
              Text('Cambiar estado', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: <Widget>[
                  if (appt.status == AppointmentStatus.programada)
                    OutlinedButton(
                      onPressed: actionsState.isLoading
                          ? null
                          : () => ref
                          .read(appointmentActionsControllerProvider.notifier)
                          .updateStatus(appt.id, AppointmentStatus.confirmada),
                      child: const Text('Confirmar'),
                    ),
                  OutlinedButton(
                    onPressed: actionsState.isLoading
                        ? null
                        : () => ref
                        .read(appointmentActionsControllerProvider.notifier)
                        .updateStatus(appt.id, AppointmentStatus.completada),
                    child: const Text('Marcar completada'),
                  ),
                  OutlinedButton(
                    onPressed: actionsState.isLoading
                        ? null
                        : () => ref
                        .read(appointmentActionsControllerProvider.notifier)
                        .updateStatus(appt.id, AppointmentStatus.noAsistio),
                    child: const Text('No asistió'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Cancelar cita',
                icon: Icons.cancel_outlined,
                variant: AppButtonVariant.outlined,
                isLoading: actionsState.isLoading,
                onPressed: () async {
                  final bool? confirmed = await showDialog<bool>(
                    context: context,
                    builder: (BuildContext dialogContext) => AlertDialog(
                      title: const Text('Cancelar cita'),
                      content: const Text('¿Seguro que deseas cancelar esta cita?'),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(false),
                          child: const Text('No'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(dialogContext).pop(true),
                          child: const Text('Sí, cancelar'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    final bool ok = await ref
                        .read(appointmentActionsControllerProvider.notifier)
                        .cancel(appt.id);
                    if (ok && context.mounted) context.pop();
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}