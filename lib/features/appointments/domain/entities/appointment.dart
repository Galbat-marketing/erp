import 'package:equatable/equatable.dart';

import 'appointment_status.dart';

class Appointment extends Equatable {
  const Appointment({
    required this.id,
    required this.title,
    required this.assignedTo,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.reminderMinutesBefore,
    this.description,
    this.customerId,
    this.customerName,
    this.assignedToName,
    this.location,
  });

  final String id;
  final String title;
  final String assignedTo;
  final DateTime startTime;
  final DateTime endTime;
  final AppointmentStatus status;
  final int reminderMinutesBefore;
  final String? description;
  final String? customerId;
  final String? customerName;
  final String? assignedToName;
  final String? location;

  Duration get duration => endTime.difference(startTime);

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    assignedTo,
    startTime,
    endTime,
    status,
    reminderMinutesBefore,
    description,
    customerId,
    customerName,
    assignedToName,
    location,
  ];
}