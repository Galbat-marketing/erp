import 'package:equatable/equatable.dart';

import 'user_role.dart';

/// Perfil de usuario de dominio (independiente de Supabase).
class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;

  UserProfile copyWith({
    String? fullName,
    UserRole? role,
    bool? isActive,
  }) {
    return UserProfile(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props =>
      <Object?>[id, email, fullName, role, isActive, createdAt];
}
