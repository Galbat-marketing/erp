import 'package:flutter/material.dart';

import '../../../../core/widgets/app_text_field.dart';

/// Wrapper fino sobre [AppTextField] específico para formularios de auth
/// (login/registro), por si en el futuro necesita comportamiento propio
/// (p. ej. mostrar/ocultar contraseña) sin tocar el widget genérico.
class AuthFormField extends StatefulWidget {
  const AuthFormField({
    required this.label,
    required this.controller,
    super.key,
    this.isPassword = false,
    this.keyboardType,
    this.validator,
    this.prefixIcon,
    this.autofillHints,
  });

  final String label;
  final TextEditingController controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final IconData? prefixIcon;
  final Iterable<String>? autofillHints;

  @override
  State<AuthFormField> createState() => _AuthFormFieldState();
}

class _AuthFormFieldState extends State<AuthFormField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      prefixIcon: widget.prefixIcon,
      obscureText: widget.isPassword && _obscured,
      autofillHints: widget.autofillHints,
      suffixIcon: widget.isPassword
          ? IconButton(
              icon: Icon(
                _obscured
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
              ),
              onPressed: () => setState(() => _obscured = !_obscured),
            )
          : null,
    );
  }
}
