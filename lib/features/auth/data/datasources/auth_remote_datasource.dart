import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exceptions.dart';
import '../models/user_profile_model.dart';

/// Acceso directo a Supabase Auth + tabla `profiles`.
///
/// Lanza [AppAuthException ] / [ServerException]; nunca expone tipos de
/// Supabase fuera de la capa de datos.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final SupabaseClient _client;

  Stream<UserProfileModel?> watchCurrentUser() {
    return _client.auth.onAuthStateChange.asyncMap((AuthState state) async {
      final User? user = state.session?.user;
      if (user == null) return null;
      return _fetchProfile(user.id);
    });
  }

  Future<UserProfileModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final User? user = response.user;
      if (user == null) {
        throw const AppAuthException('No se pudo iniciar sesión.');
      }
      return _fetchProfile(user.id);
    } on AuthApiException catch (e) {
      throw AppAuthException(_mapAuthError(e.message));
    }
  }

  Future<UserProfileModel> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final AuthResponse response = await _client.auth.signUp(
        email: email,
        password: password,
        data: <String, dynamic>{'full_name': fullName},
      );
      final User? user = response.user;
      if (user == null) {
        throw const AppAuthException('No se pudo completar el registro.');
      }
      // El trigger `handle_new_user` en Postgres crea la fila en `profiles`
      // automáticamente (rol por defecto: 'usuario'). Pequeño margen para
      // que el trigger complete antes de leerla.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return _fetchProfile(user.id);
    } on AuthApiException catch (e) {
      throw AppAuthException(_mapAuthError(e.message));
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthApiException catch (e) {
      throw AppAuthException(e.message);
    }
  }

  Future<UserProfileModel?> getCurrentUser() async {
    final User? user = _client.auth.currentUser;
    if (user == null) return null;
    return _fetchProfile(user.id);
  }

  Future<UserProfileModel> _fetchProfile(String userId) async {
    try {
      final Map<String, dynamic> data =
          await _client.from('profiles').select().eq('id', userId).single();
      return UserProfileModel.fromJson(data);
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo cargar el perfil: ${e.message}');
    }
  }

  String _mapAuthError(String raw) {
    final String lower = raw.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Correo o contraseña incorrectos.';
    }
    if (lower.contains('user already registered')) {
      return 'Este correo ya está registrado.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Debes confirmar tu correo antes de iniciar sesión.';
    }
    return raw;
  }
}
