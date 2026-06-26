import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/logger.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

final FutureProvider<List<UserProfile>> allUsersProvider =
FutureProvider<List<UserProfile>>((Ref ref) async {
  final client = ref.watch(supabaseClientProvider);
  try {
    final List<dynamic> data =
    await client.rpc<List<dynamic>>('get_all_users');
    return data.map((dynamic e) {
      final Map<String, dynamic> json = e as Map<String, dynamic>;
      return UserProfile(
        id: json['id'] as String,
        email: json['email'] as String,
        fullName: (json['full_name'] as String?) ?? '',
        role: UserRole.fromString(json['role'] as String),
        isActive: json['is_active'] as bool,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
    }).toList();
  } catch (e, s) {
    appLogger.e('Error cargando usuarios', error: e, stackTrace: s);
    throw Exception('No se pudieron cargar los usuarios: $e');
  }
});

sealed class UserManagementState {
  const UserManagementState();
}

class UserManagementIdle extends UserManagementState {
  const UserManagementIdle();
}

class UserManagementLoading extends UserManagementState {
  const UserManagementLoading();
}

class UserManagementError extends UserManagementState {
  const UserManagementError(this.message);
  final String message;
}

final NotifierProvider<UserManagementController, UserManagementState>
userManagementControllerProvider =
NotifierProvider<UserManagementController, UserManagementState>(
  UserManagementController.new,
);

class UserManagementController extends Notifier<UserManagementState> {
  @override
  UserManagementState build() => const UserManagementIdle();

  Future<void> updateRole(String userId, UserRole newRole) async {
    state = const UserManagementLoading();
    try {
      await ref.read(supabaseClientProvider).rpc<void>(
        'update_user_role',
        params: <String, dynamic>{
          'p_user_id': userId,
          'p_role': newRole.value,
        },
      );
      ref.invalidate(allUsersProvider);
      state = const UserManagementIdle();
    } catch (e) {
      state = UserManagementError(e.toString());
    }
  }

  Future<void> setActive(String userId, bool active) async {
    state = const UserManagementLoading();
    try {
      await ref.read(supabaseClientProvider).rpc<void>(
        'set_user_active',
        params: <String, dynamic>{
          'p_user_id': userId,
          'p_active': active,
        },
      );
      ref.invalidate(allUsersProvider);
      state = const UserManagementIdle();
    } catch (e) {
      state = UserManagementError(e.toString());
    }
  }
}