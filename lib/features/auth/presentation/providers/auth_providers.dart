import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import '../../../../core/config/supabase_config.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/result.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import 'auth_state.dart';

export 'auth_state.dart';

// --- Infraestructura ---

final Provider<SupabaseClient> supabaseClientProvider =
Provider<SupabaseClient>((Ref ref) => SupabaseConfig.client);

final Provider<AuthRemoteDataSource> authRemoteDataSourceProvider =
Provider<AuthRemoteDataSource>(
      (Ref ref) => AuthRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final Provider<AuthRepository> authRepositoryProvider =
Provider<AuthRepository>(
      (Ref ref) => AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider)),
);

// --- Usecases ---

final Provider<SignInUseCase> signInUseCaseProvider = Provider<SignInUseCase>(
      (Ref ref) => SignInUseCase(ref.watch(authRepositoryProvider)),
);

final Provider<SignUpUseCase> signUpUseCaseProvider = Provider<SignUpUseCase>(
      (Ref ref) => SignUpUseCase(ref.watch(authRepositoryProvider)),
);

final Provider<SignOutUseCase> signOutUseCaseProvider =
Provider<SignOutUseCase>(
      (Ref ref) => SignOutUseCase(ref.watch(authRepositoryProvider)),
);

final Provider<GetCurrentUserUseCase> getCurrentUserUseCaseProvider =
Provider<GetCurrentUserUseCase>(
      (Ref ref) => GetCurrentUserUseCase(ref.watch(authRepositoryProvider)),
);

// --- Estado reactivo de sesión ---

/// Escucha cambios de sesión en tiempo real (login/logout/expiración de
/// token) directamente desde el repositorio.
final StreamProvider<UserProfile?> _currentUserStreamProvider =
StreamProvider<UserProfile?>((Ref ref) {
  return ref.watch(authRepositoryProvider).watchCurrentUser();
});

/// [AuthState] derivado del stream de sesión + acciones manuales
/// (sign in / sign up / sign out) vía [AuthController].
final NotifierProvider<AuthController, AuthState> authStateProvider =
NotifierProvider<AuthController, AuthState>(AuthController.new);

/// Alias usado por la UI para disparar acciones (login, logout, registro).
final NotifierProvider<AuthController, AuthState> authControllerProvider =
    authStateProvider;

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.listen<AsyncValue<UserProfile?>>(_currentUserStreamProvider,
            (AsyncValue<UserProfile?>? previous, AsyncValue<UserProfile?> next) {
          next.when(
            data: (UserProfile? profile) {
              state = profile != null
                  ? AuthAuthenticated(profile)
                  : const AuthUnauthenticated();
            },
            loading: () => state = const AuthLoading(),
            error: (Object error, StackTrace stackTrace) {
              appLogger.e('Error en stream de sesión', error: error, stackTrace: stackTrace);
              state = const AuthUnauthenticated();
            },
          );
        }, fireImmediately: true);

    return const AuthInitial();
  }

  Future<void> signIn({required String email, required String password}) async {
    state = const AuthLoading();
    final Result<UserProfile> result = await ref.read(signInUseCaseProvider).call(
      email: email,
      password: password,
    );
    state = result.when(
      success: AuthAuthenticated.new,
      failure: (failure) => AuthFailureState(failure.message),
    );
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    state = const AuthLoading();
    final Result<UserProfile> result = await ref.read(signUpUseCaseProvider).call(
      email: email,
      password: password,
      fullName: fullName,
    );
    state = result.when(
      success: AuthAuthenticated.new,
      failure: (failure) => AuthFailureState(failure.message),
    );
  }

  Future<void> signOut() async {
    await ref.read(signOutUseCaseProvider).call();
    state = const AuthUnauthenticated();
  }
}

// --- Selectores convenientes ---

final Provider<UserProfile?> currentUserProvider = Provider<UserProfile?>((Ref ref) {
  final AuthState state = ref.watch(authStateProvider);
  return state is AuthAuthenticated ? state.profile : null;
});

final Provider<UserRole?> currentUserRoleProvider = Provider<UserRole?>((Ref ref) {
  return ref.watch(currentUserProvider)?.role;
});