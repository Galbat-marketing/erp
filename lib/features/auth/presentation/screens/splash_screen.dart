import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Pantalla mostrada brevemente mientras [AuthController] determina si
/// hay una sesión activa. El router redirige automáticamente desde aquí.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.apartment_rounded, size: 56, color: AppColors.primary),
            SizedBox(height: 16),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ],
        ),
      ),
    );
  }
}
