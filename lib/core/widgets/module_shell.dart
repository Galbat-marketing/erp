import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../routing/app_router.dart';

/// Envuelve cualquier pantalla raíz de módulo para que el botón
/// atrás (hardware en Android o gesto en iOS) navegue al dashboard
/// en vez de salir de la app o ir a una ruta anterior del stack.
class ModuleShell extends StatelessWidget {
  const ModuleShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          context.go(AppRoutes.dashboard);
        }
      },
      child: child,
    );
  }
}