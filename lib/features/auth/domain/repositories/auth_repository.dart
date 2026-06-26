import '../../../../core/utils/result.dart';
import '../entities/user_profile.dart';

/// Contrato de autenticación. La capa de presentación solo conoce esta
/// interfaz; la implementación concreta (Supabase) vive en `data/`.
abstract class AuthRepository {
  Stream<UserProfile?> watchCurrentUser();

  Future<Result<UserProfile>> signIn({
    required String email,
    required String password,
  });

  Future<Result<UserProfile>> signUp({
    required String email,
    required String password,
    required String fullName,
  });

  Future<Result<void>> signOut();

  Future<Result<UserProfile?>> getCurrentUser();
}