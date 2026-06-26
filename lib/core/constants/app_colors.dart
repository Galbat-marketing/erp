import 'package:flutter/material.dart';

/// Paleta de colores de la aplicación.
///
/// Diseño editorial: azul profundo como color de marca, acentos cálidos
/// para estados (éxito/alerta/error), y neutros cuidados para light/dark.
abstract class AppColors {
  // Marca
  static const Color primary = Color(0xFF1B2A4A);
  static const Color primaryLight = Color(0xFF2E4373);
  static const Color secondary = Color(0xFFC9A24B);

  // Estados
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFED6C02);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF0288D1);

  // Neutros - tema claro
  static const Color lightBackground = Color(0xFFF7F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE3E6EB);
  static const Color lightTextPrimary = Color(0xFF1A1C1E);
  static const Color lightTextSecondary = Color(0xFF5C6470);

  // Neutros - tema oscuro
  static const Color darkBackground = Color(0xFF121417);
  static const Color darkSurface = Color(0xFF1C1F23);
  static const Color darkBorder = Color(0xFF2C3036);
  static const Color darkTextPrimary = Color(0xFFEDEEF0);
  static const Color darkTextSecondary = Color(0xFFA3AAB5);

  // Específicos de dominio (gráficos contables)
  static const Color income = Color(0xFF2E7D32);
  static const Color expense = Color(0xFFC62828);
  static const Color neutralChart = Color(0xFF8E99A8);
}
