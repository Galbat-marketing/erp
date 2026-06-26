import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/appointments_remote_datasource.dart';
import '../../data/repositories/appointments_repository_impl.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/appointment_status.dart';
import '../../domain/repositories/appointments_repository.dart';
import '../../domain/usecases/cancel_appointment_usecase.dart';
import '../../domain/usecases/create_appointment_usecase.dart';
import '../../domain/usecases/get_appointments_in_range_usecase.dart';
import '../../domain/usecases/get_appointments_usecase.dart';
import '../../domain/usecases/update_appointment_usecase.dart';
import '../../../../core/services/fcm_service.dart';

// --- Infraestructura ---

final Provider<AppointmentsRemoteDataSource> appointmentsRemoteDataSourceProvider =
Provider<AppointmentsRemoteDataSource>(
      (Ref ref) => AppointmentsRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final Provider<AppointmentsRepository> appointmentsRepositoryProvider =
Provider<AppointmentsRepository>(
      (Ref ref) => AppointmentsRepositoryImpl(
    ref.watch(appointmentsRemoteDataSourceProvider),
    currentUserId: () => ref.read(supabaseClientProvider).auth.currentUser!.id,
  ),
);

// --- Usecases ---

final Provider<GetAppointmentsInRangeUseCase>
getAppointmentsInRangeUseCaseProvider =
Provider<GetAppointmentsInRangeUseCase>(
      (Ref ref) =>
      GetAppointmentsInRangeUseCase(ref.watch(appointmentsRepositoryProvider)),
);

final Provider<GetAppointmentUseCase> getAppointmentUseCaseProvider =
Provider<GetAppointmentUseCase>(
      (Ref ref) => GetAppointmentUseCase(ref.watch(appointmentsRepositoryProvider)),
);

final Provider<CreateAppointmentUseCase> createAppointmentUseCaseProvider =
Provider<CreateAppointmentUseCase>(
      (Ref ref) =>
      CreateAppointmentUseCase(ref.watch(appointmentsRepositoryProvider)),
);

final Provider<UpdateAppointmentUseCase> updateAppointmentUseCaseProvider =
Provider<UpdateAppointmentUseCase>(
      (Ref ref) =>
      UpdateAppointmentUseCase(ref.watch(appointmentsRepositoryProvider)),
);

final Provider<CancelAppointmentUseCase> cancelAppointmentUseCaseProvider =
Provider<CancelAppointmentUseCase>(
      (Ref ref) =>
      CancelAppointmentUseCase(ref.watch(appointmentsRepositoryProvider)),
);

// --- Rango visible del calendario (mes actual por defecto) ---

class CalendarRange {
  const CalendarRange({required this.start, required this.end});
  final DateTime start;
  final DateTime end;
}

final calendarRangeProvider = NotifierProvider<CalendarRangeNotifier, CalendarRange>(
  CalendarRangeNotifier.new,
);

class CalendarRangeNotifier extends Notifier<CalendarRange> {
  @override
  CalendarRange build() {
    final DateTime now = DateTime.now();
    return CalendarRange(
      start: DateTime(now.year, now.month, 1).subtract(const Duration(days: 7)),
      end: DateTime(now.year, now.month + 1, 0).add(const Duration(days: 7)),
    );
  }

  void setRange(CalendarRange range) => state = range;
}

final FutureProvider<List<Appointment>> appointmentsInRangeProvider =
FutureProvider<List<Appointment>>((Ref ref) async {
  final CalendarRange range = ref.watch(calendarRangeProvider);
  final Result<List<Appointment>> result =
  await ref.watch(getAppointmentsInRangeUseCaseProvider).call(
    start: range.start,
    end: range.end,
  );
  return result.when(
    success: (List<Appointment> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final appointmentDetailProvider =
FutureProvider.family<Appointment, String>(
      (Ref ref, String id) async {
    final Result<Appointment> result =
    await ref.watch(getAppointmentUseCaseProvider).call(id);
    return result.when(
      success: (Appointment data) => data,
      failure: (failure) => throw Exception(failure.message),
    );
  },
);

// --- Controlador: formulario de cita ---

sealed class AppointmentFormState {
  const AppointmentFormState();
}

class AppointmentFormIdle extends AppointmentFormState {
  const AppointmentFormIdle();
}

class AppointmentFormSubmitting extends AppointmentFormState {
  const AppointmentFormSubmitting();
}

class AppointmentFormSuccess extends AppointmentFormState {
  const AppointmentFormSuccess(this.appointmentId);
  final String appointmentId;
}

class AppointmentFormError extends AppointmentFormState {
  const AppointmentFormError(this.message);
  final String message;
}

final NotifierProvider<AppointmentFormController, AppointmentFormState>
appointmentFormControllerProvider =
NotifierProvider<AppointmentFormController, AppointmentFormState>(
  AppointmentFormController.new,
);

class AppointmentFormController extends Notifier<AppointmentFormState> {
  @override
  AppointmentFormState build() => const AppointmentFormIdle();

  Future<void> create({
    required String title,
    required String assignedTo,
    required DateTime startTime,
    required DateTime endTime,
    String? description,
    String? customerId,
    String? location,
    int reminderMinutesBefore = 60,
  }) async {
    state = const AppointmentFormSubmitting();

    final Result<String> result = await ref.read(createAppointmentUseCaseProvider).call(
      title: title,
      assignedTo: assignedTo,
      startTime: startTime,
      endTime: endTime,
      description: description,
      customerId: customerId,
      location: location,
      reminderMinutesBefore: reminderMinutesBefore,
    );

    state = result.when(
      success: AppointmentFormSuccess.new,
      failure: (failure) => AppointmentFormError(failure.message),
    );

    if (result.isSuccess) {
      ref.invalidate(appointmentsInRangeProvider);
    }
  }

  void reset() => state = const AppointmentFormIdle();
}

// --- Controlador: acciones sobre una cita existente (cambiar estado/cancelar) ---

final NotifierProvider<AppointmentActionsController, AsyncValue<void>>
appointmentActionsControllerProvider =
NotifierProvider<AppointmentActionsController, AsyncValue<void>>(
  AppointmentActionsController.new,
);

class AppointmentActionsController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue<void>.data(null);

  Future<bool> updateStatus(String id, AppointmentStatus status) async {
    state = const AsyncValue<void>.loading();
    final Result<void> result =
    await ref.read(updateAppointmentUseCaseProvider).call(id: id, status: status);
    state = result.when(
      success: (_) => const AsyncValue<void>.data(null),
      failure: (failure) => AsyncValue<void>.error(failure.message, StackTrace.current),
    );
    if (result.isSuccess) {
      ref.invalidate(appointmentsInRangeProvider);
      ref.invalidate(appointmentDetailProvider(id));
    }
    return result.isSuccess;
  }

  Future<bool> cancel(String id) async {
    state = const AsyncValue<void>.loading();
    final Result<void> result =
    await ref.read(cancelAppointmentUseCaseProvider).call(id);
    state = result.when(
      success: (_) => const AsyncValue<void>.data(null),
      failure: (failure) => AsyncValue<void>.error(failure.message, StackTrace.current),
    );
    if (result.isSuccess) {
      ref.invalidate(appointmentsInRangeProvider);
      ref.invalidate(appointmentDetailProvider(id));
    }
    return result.isSuccess;
  }
}

// --- FCM: registro de token al iniciar sesión ---

final FutureProvider<void> registerFcmTokenOnStartupProvider =
FutureProvider<void>((Ref ref) async {
  final FcmService fcmService = FcmService(FirebaseMessaging.instance);
  final String? token = await fcmService.initializeAndGetToken();
  if (token == null) return;

  await ref.read(appointmentsRepositoryProvider).registerFcmToken(
    token: token,
    platform: fcmService.currentPlatformLabel,
  );

  fcmService.listenTokenRefresh((String newToken) async {
    await ref.read(appointmentsRepositoryProvider).registerFcmToken(
      token: newToken,
      platform: fcmService.currentPlatformLabel,
    );
  });
});

