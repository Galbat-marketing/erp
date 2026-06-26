import '../../domain/entities/appointment.dart';
import '../../domain/entities/appointment_status.dart';

class AppointmentModel extends Appointment {
  const AppointmentModel({
    required super.id,
    required super.title,
    required super.assignedTo,
    required super.startTime,
    required super.endTime,
    required super.status,
    required super.reminderMinutesBefore,
    super.description,
    super.customerId,
    super.customerName,
    super.assignedToName,
    super.location,
  });

  /// Mapea el resultado de la RPC `get_appointments_in_range`
  /// (columnas planas, ya con nombres resueltos).
  factory AppointmentModel.fromRpcJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'] as String,
      title: json['title'] as String,
      assignedTo: json['assigned_to'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      status: AppointmentStatus.fromString(json['status'] as String),
      reminderMinutesBefore: json['reminder_minutes_before'] as int,
      description: json['description'] as String?,
      customerId: json['customer_id'] as String?,
      customerName: json['customer_name'] as String?,
      assignedToName: json['assigned_to_name'] as String?,
      location: json['location'] as String?,
    );
  }

  /// Mapea una fila directa de `appointments`, opcionalmente con joins
  /// embebidos a `customers` y `profiles`.
  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? customerJson =
    json['customers'] as Map<String, dynamic>?;
    final Map<String, dynamic>? profileJson =
    json['profiles'] as Map<String, dynamic>?;

    return AppointmentModel(
      id: json['id'] as String,
      title: json['title'] as String,
      assignedTo: json['assigned_to'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      status: AppointmentStatus.fromString(json['status'] as String),
      reminderMinutesBefore: json['reminder_minutes_before'] as int,
      description: json['description'] as String?,
      customerId: json['customer_id'] as String?,
      customerName: customerJson?['full_name'] as String?,
      assignedToName: profileJson?['full_name'] as String?,
      location: json['location'] as String?,
    );
  }

  Map<String, dynamic> toInsertJson({required String createdBy}) {
    return <String, dynamic>{
      'title': title,
      'description': description,
      'customer_id': customerId,
      'assigned_to': assignedTo,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'location': location,
      'reminder_minutes_before': reminderMinutesBefore,
      'created_by': createdBy,
    };
  }
}