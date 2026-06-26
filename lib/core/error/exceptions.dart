/// Excepciones técnicas lanzadas por datasources (Supabase, HTTP, etc).
///
/// Se capturan en la capa de repositorio y se mapean a [Failure].
class ServerException implements Exception {
  const ServerException([this.message = 'Error en el servidor.']);
  final String message;
}

class AppAuthException implements Exception {
  const AppAuthException([this.message = 'Error de autenticación.']);
  final String message;
}

class CacheException implements Exception {
  const CacheException([this.message = 'Error de caché local.']);
  final String message;
}
