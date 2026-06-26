import 'package:supabase_flutter/supabase_flutter.dart';

import 'env.dart';

/// Wrapper de inicialización de Supabase.
///
/// Llamar a [SupabaseConfig.initialize] una sola vez en `main.dart`,
/// antes de `runApp`.
abstract class SupabaseConfig {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePubKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
      realtimeClientOptions: const RealtimeClientOptions(
        eventsPerSecond: 10,
      ),
    );
  }
}
