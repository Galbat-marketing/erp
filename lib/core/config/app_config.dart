import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// Metadatos y flags globales de la aplicación.
abstract class AppConfig {
  static const String appName = 'ERP Suite';
  static const String appVersion = '0.1.0';

  static bool get isWeb => kIsWeb;

  static bool get isDesktop {
    if (kIsWeb) return false;
    return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
  }

  static bool get isMobile {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  /// Breakpoint para layouts responsivos (sidebar fijo vs. drawer).
  static const double desktopBreakpoint = 1100;
  static const double tabletBreakpoint = 700;
}