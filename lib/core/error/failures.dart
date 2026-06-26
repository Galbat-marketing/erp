import 'package:equatable/equatable.dart';

/// Errores de dominio, independientes de la fuente (Supabase, red, etc).
///
/// La capa de datos traduce excepciones técnicas a [Failure]s; la capa de
/// presentación nunca debería ver una excepción cruda.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Error en el servidor.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sin conexión a internet.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Error de autenticación.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Datos inválidos.']);
}

class PermissionFailure extends Failure {
  const PermissionFailure(
      [super.message = 'No tienes permiso para esta acción.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Recurso no encontrado.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Ocurrió un error inesperado.']);
}