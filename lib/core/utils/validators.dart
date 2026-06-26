/// Validadores de formulario reutilizables en toda la app.
abstract class Validators {
  static final RegExp _emailRegex =
      RegExp(r'^[\w\.\-+]+@([\w\-]+\.)+[\w\-]{2,}$');

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo es obligatorio.';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Correo electrónico inválido.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es obligatoria.';
    }
    if (value.length < 8) {
      return 'Debe tener al menos 8 caracteres.';
    }
    return null;
  }

  static String? required(String? value, {String field = 'Este campo'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field es obligatorio.';
    }
    return null;
  }

  static String? positiveNumber(String? value, {String field = 'El valor'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field es obligatorio.';
    }
    final double? parsed = double.tryParse(value.replaceAll(',', '.'));
    if (parsed == null) {
      return '$field debe ser un número válido.';
    }
    if (parsed < 0) {
      return '$field no puede ser negativo.';
    }
    return null;
  }
}
