import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Acceso centralizado a variables de entorno.
///
/// Carga el archivo `.env` (no versionado) en tiempo de arranque.
/// Ver `.env.example` para la lista de claves requeridas.
abstract class Env {
  static String get supabaseUrl => _require('SUPABASE_URL');
  static String get supabasePubKey => _require('SUPABASE_PUB_KEY');

  
  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }

  static String _require(String key) {
    final String? value = dotenv.env[key];
    if (value == null || value.isEmpty || value.startsWith('YOUR_')) {
      throw StateError(
        'Falta configurar "$key" en el archivo .env. '
        'Copia .env.example a .env y rellena tus credenciales reales de Supabase.',
      );
    }
    return value;
  }
}
