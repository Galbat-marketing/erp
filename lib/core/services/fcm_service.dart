import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

import '../utils/logger.dart';

/// Maneja permisos, obtención de token y listeners de FCM.
///
/// Nota multiplataforma:
/// - Android/iOS/Web: FCM funciona de forma nativa.
/// - macOS: soportado vía firebase_messaging con configuración APNs.
/// - Windows/Linux: FCM NO tiene soporte oficial de Firebase. En esas
///   plataformas este servicio se vuelve un no-op seguro (no falla, pero
///   tampoco registra token ni recibe push). Para recordatorios en
///   desktop sin push real, ver `notification_scheduler.dart`, que usa
///   notificaciones locales basadas en polling como alternativa.
class FcmService {
  FcmService(this._messaging);

  final FirebaseMessaging _messaging;

  bool get _isSupportedPlatform {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  Future<String?> initializeAndGetToken({String? vapidKey}) async {
    if (!_isSupportedPlatform) {
      appLogger.w('FCM no está soportado en esta plataforma; se omite.');
      return null;
    }

    final NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      appLogger.w('Permiso de notificaciones denegado por el usuario.');
      return null;
    }

    try {
      final String? token = kIsWeb
          ? await _messaging.getToken(vapidKey: vapidKey)
          : await _messaging.getToken();
      return token;
    } catch (error, stackTrace) {
      appLogger.e('Error al obtener token FCM', error: error, stackTrace: stackTrace);
      return null;
    }
  }

  /// Llama [onRefresh] cada vez que el token cambia (rotación periódica
  /// que hace el SDK de Firebase); hay que re-registrarlo en Supabase.
  void listenTokenRefresh(void Function(String newToken) onRefresh) {
    if (!_isSupportedPlatform) return;
    _messaging.onTokenRefresh.listen(onRefresh);
  }

  /// Notificaciones recibidas con la app en primer plano.
  void listenForegroundMessages(void Function(RemoteMessage message) onMessage) {
    if (!_isSupportedPlatform) return;
    FirebaseMessaging.onMessage.listen(onMessage);
  }

  /// El usuario tocó la notificación y la app pasó a primer plano.
  void listenMessageOpenedApp(void Function(RemoteMessage message) onOpened) {
    if (!_isSupportedPlatform) return;
    FirebaseMessaging.onMessageOpenedApp.listen(onOpened);
  }

  String get currentPlatformLabel {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.macOS:
        return 'macos';
      case TargetPlatform.windows:
        return 'windows';
      case TargetPlatform.linux:
        return 'linux';
      default:
        return 'unknown';
    }
  }
}

/// Handler de mensajes en background. DEBE ser una función de nivel
/// superior (top-level) o estática, anotada con `@pragma('vm:entry-point')`,
/// y registrada en `main.dart` ANTES de `runApp`.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  appLogger.i('Mensaje recibido en background: ${message.messageId}');
}