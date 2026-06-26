import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/appointment_status.dart';
import '../../domain/repositories/appointments_repository.dart';
import '../datasources/appointments_remote_datasource.dart';
import '../models/appointment_model.dart';

class AppointmentsRepositoryImpl implements AppointmentsRepository {
  AppointmentsRepositoryImpl(this._remote, {required String Function() currentUserId})
      : _currentUserId = currentUserId;

  final AppointmentsRemoteDataSource _remote;
  final String Function() _currentUserId;

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success<T>(await action());
    } on ServerException catch (e) {
      return Error<T>(ServerFailure(e.message));
    } on AppAuthException  catch (e) {
      return Error<T>(AuthFailure(e.message));
    } catch (_) {
      return Error<T>(const UnknownFailure());
    }
  }

  @override
  Future<Result<List<Appointment>>> getAppointmentsInRange({
    required DateTime start,
    required DateTime end,
  }) {
    return _guard(() => _remote.getAppointmentsInRange(start: start, end: end));
  }

  @override
  Future<Result<Appointment>> getAppointmentById(String id) =>
      _guard(() => _remote.getAppointmentById(id));

  @override
  Future<Result<String>> createAppointment({
    required String title,
    required String assignedTo,
    required DateTime startTime,
    required DateTime endTime,
    String? description,
    String? customerId,
    String? location,
    int reminderMinutesBefore = 60,
  }) {
    final AppointmentModel draft = AppointmentModel(
      id: '',
      title: title,
      assignedTo: assignedTo,
      startTime: startTime,
      endTime: endTime,
      status: AppointmentStatus.programada,
      reminderMinutesBefore: reminderMinutesBefore,
      description: description,
      customerId: customerId,
      location: location,
    );
    return _guard(
          () => _remote.createAppointment(draft.toInsertJson(createdBy: _currentUserId())),
    );
  }

  @override
  Future<Result<void>> updateAppointment({
    required String id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    String? location,
    AppointmentStatus? status,
    int? reminderMinutesBefore,
  }) {
    final Map<String, dynamic> updateJson = <String, dynamic>{
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (startTime != null) 'start_time': startTime.toIso8601String(),
      if (endTime != null) 'end_time': endTime.toIso8601String(),
      if (location != null) 'location': location,
      if (status != null) 'status': status.value,
      if (reminderMinutesBefore != null)
        'reminder_minutes_before': reminderMinutesBefore,
      // Si se reprograma el horario, se debe re-armar el recordatorio.
      if (startTime != null) 'reminder_sent': false,
    };
    return _guard(() => _remote.updateAppointment(id, updateJson));
  }

  @override
  Future<Result<void>> cancelAppointment(String id) =>
      _guard(() => _remote.cancelAppointment(id));

  @override
  Future<Result<void>> registerFcmToken({
    required String token,
    required String platform,
  }) {
    return _guard(() => _remote.registerFcmToken(token: token, platform: platform));
  }
}