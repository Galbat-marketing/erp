import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/appointment.dart';
import '../providers/appointments_providers.dart';
import '../widgets/appointment_tile.dart';

class AppointmentsCalendarScreen extends ConsumerStatefulWidget {
  const AppointmentsCalendarScreen({super.key});

  @override
  ConsumerState<AppointmentsCalendarScreen> createState() =>
      _AppointmentsCalendarScreenState();
}

class _AppointmentsCalendarScreenState
    extends ConsumerState<AppointmentsCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  Map<DateTime, List<Appointment>> _groupByDay(List<Appointment> appointments) {
    final Map<DateTime, List<Appointment>> grouped = <DateTime, List<Appointment>>{};
    for (final Appointment appt in appointments) {
      final DateTime day = DateTime(
        appt.startTime.year,
        appt.startTime.month,
        appt.startTime.day,
      );
      grouped.putIfAbsent(day, () => <Appointment>[]).add(appt);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Appointment>> appointmentsAsync =
    ref.watch(appointmentsInRangeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Citas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.appointmentForm, extra: _selectedDay),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva cita'),
      ),
      body: appointmentsAsync.when(
        loading: () => const LoadingIndicator(),
        error: (Object error, StackTrace stackTrace) => ErrorView(
          message: 'No se pudieron cargar las citas.',
          onRetry: () => ref.invalidate(appointmentsInRangeProvider),
        ),
        data: (List<Appointment> appointments) {
          final Map<DateTime, List<Appointment>> grouped = _groupByDay(appointments);
          final DateTime normalizedSelected =
          DateTime(_selectedDay.year, _selectedDay.month, _selectedDay.day);
          final List<Appointment> dayAppointments =
          (grouped[normalizedSelected] ?? <Appointment>[])
            ..sort((Appointment a, Appointment b) => a.startTime.compareTo(b.startTime));

          return Column(
            children: <Widget>[
              TableCalendar<Appointment>(
                firstDay: DateTime.now().subtract(const Duration(days: 365)),
                lastDay: DateTime.now().add(const Duration(days: 365)),
                focusedDay: _focusedDay,
                selectedDayPredicate: (DateTime day) => isSameDay(day, _selectedDay),
                calendarFormat: _calendarFormat,
                availableCalendarFormats: const <CalendarFormat, String>{
                  CalendarFormat.month: 'Mes',
                  CalendarFormat.week: 'Semana',
                },
                eventLoader: (DateTime day) {
                  final DateTime normalized = DateTime(day.year, day.month, day.day);
                  return grouped[normalized] ?? <Appointment>[];
                },
                onDaySelected: (DateTime selected, DateTime focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  });
                },
                onFormatChanged: (CalendarFormat format) {
                  setState(() => _calendarFormat = format);
                },
                onPageChanged: (DateTime focused) {
                  _focusedDay = focused;
                  // Si el usuario navega fuera del rango cargado,
                  // se amplía el rango y se vuelve a consultar.
                  final CalendarRange range = ref.read(calendarRangeProvider);
                  if (focused.isBefore(range.start) || focused.isAfter(range.end)) {
                    ref.read(calendarRangeProvider.notifier).state = CalendarRange(
                      start: DateTime(focused.year, focused.month - 1, 1),
                      end: DateTime(focused.year, focused.month + 2, 0),
                    );
                  }
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: dayAppointments.isEmpty
                    ? const Center(child: Text('No hay citas este día.'))
                    : ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: dayAppointments.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Appointment appt = dayAppointments[index];
                    return AppointmentTile(
                      appointment: appt,
                      onTap: () => context.push(
                        AppRoutes.appointmentDetail.replaceFirst(':id', appt.id),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}