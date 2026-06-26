import '../../domain/entities/user_profile.dart';
import '../../domain/entities/user_role.dart';

/// Modelo de datos: sabe serializar/deserializar la fila de la tabla
/// `profiles` en Supabase. El resto de la app nunca ve este tipo,
/// solo [UserProfile].
class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    required super.email,
    required super.fullName,
    required super.role,
    required super.isActive,
    required super.createdAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: (json['full_name'] as String?) ?? '',
      role: UserRole.fromString(json['role'] as String? ?? 'usuario'),
      isActive: (json['is_active'] as bool?) ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role.value,
      'is_active': isActive,
    };
  }
}
