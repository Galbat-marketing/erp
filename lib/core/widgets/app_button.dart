import 'package:flutter/material.dart';

/// Botón primario con estado de carga incorporado, para no duplicar
/// `if (isLoading) CircularProgressIndicator() else Text(...)` por todas
/// las pantallas de formularios (login, ventas, citas, etc.).
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.isLoading = false,
    this.icon,
    this.expanded = true,
    this.variant = AppButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool expanded;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final bool disabled = isLoading || onPressed == null;

    final Widget child = isLoading
        ? const SizedBox(
            width: 18,
            height: 18,
            child:
                CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    final Widget button = variant == AppButtonVariant.primary
        ? ElevatedButton(onPressed: disabled ? null : onPressed, child: child)
        : OutlinedButton(onPressed: disabled ? null : onPressed, child: child);

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

enum AppButtonVariant { primary, outlined }
