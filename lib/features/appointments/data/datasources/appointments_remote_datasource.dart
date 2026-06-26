import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exceptions.dart';
import '../models/appointment_model.dart';

class AppointmentsRemoteDataSource {
  AppointmentsRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<AppointmentModel>> getAppointmentsInRange({
    required DateTime start,
    required DateTime end,
  }) async {
    try {
      final List<dynamic> data = await _client.rpc<List<dynamic>>(
        'get_appointments_in_range',
        params: <String, dynamic>{
          'start_range': start.toIso8601String(),
          'end_range': end.toIso8601String(),
        },
      );
      return data
          .map((dynamic e) =>
          AppointmentModel.fromRpcJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar las citas: ${e.message}');
    }
  }

  Future<AppointmentModel> getAppointmentById(String id) async {
    try {
      final Map<String, dynamic> data = await _client
          .from('appointments')
          .select('*, customers(full_name), profiles(full_name)')
          .eq('id', id)
          .single();
      return AppointmentModel.fromJson(data);
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo cargar la cita: ${e.message}');
    }
  }

  Future<String> createAppointment(Map<String, dynamic> insertJson) async {
    try {
      final Map<String, dynamic> data = await _client
          .from('appointments')
          .insert(insertJson)
          .select('id')
          .single();
      return data['id'] as String;
    } on PostgrestException catch (e) {
      if (e.code == '23P01') {
        // Violación de la exclusion constraint (horario solapado).
        throw const ServerException(
          'Ese empleado ya tiene una cita en ese horario. Elige otro horario.',
        );
      }
      throw ServerException('No se pudo crear la cita: ${e.message}');
    }
  }

  Future<void> updateAppointment(String id, Map<String, dynamic> updateJson) async {
    try {
      await _client.from('appointments').update(updateJson).eq('id', id);
    } on PostgrestException catch (e) {
      if (e.code == '23P01') {
        throw const ServerException(
          'Ese empleado ya tiene una cita en ese horario. Elige otro horario.',
        );
      }
      throw ServerException('No se pudo actualizar la cita: ${e.message}');
    }
  }

  Future<void> cancelAppointment(String id) async {
    try {
      await _client
          .from('appointments')
          .update(<String, dynamic>{'status': 'cancelada'})
          .eq('id', id);
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo cancelar la cita: ${e.message}');
    }
  }

  Future<void> registerFcmToken({
    required String token,
    required String platform,
  }) async {
    try {
      await _client.rpc<void>(
        'upsert_fcm_token',
        params: <String, dynamic>{'p_token': token, 'p_platform': platform},
      );
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo registrar el token de notificaciones: ${e.message}');
    }
  }
}