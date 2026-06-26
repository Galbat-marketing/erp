import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:newerp/firebase_options.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/config/supabase_config.dart';
import 'core/services/fcm_service.dart';
import 'core/utils/logger.dart';
import 'features/appointments/presentation/providers/appointments_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Env.load();
    await SupabaseConfig.initialize();

    // Firebase es opcional: si no hay `firebase_options.dart` configurado
    // (ver nota abajo), se omite sin tumbar la app completa.
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform, // ← usa las opciones generadas
      );
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      appLogger.i('Firebase inicializado correctamente.');
    } catch (error, stackTrace) {
      appLogger.w('Firebase no se pudo inicializar: $error');
    }
  } catch (error, stackTrace) {
    appLogger.e('Error al inicializar la app', error: error, stackTrace: stackTrace);
    rethrow;
  }

  runApp(const ProviderScope(child: ErpApp()));
}