import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show OtpType;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_form_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authControllerProvider.notifier).signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }


  Future<void> _resendConfirmationEmail(
      BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(supabaseClientProvider).auth.resend(
        type: OtpType.signup,
        email: _emailController.text.trim(),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Correo de confirmación reenviado. Revisa tu bandeja.'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al reenviar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    ref.listen<AuthState>(authControllerProvider,
            (AuthState? previous, AuthState next) {
          if (next is AuthFailureState) {
            if (next.message.contains('confirmar') ||
                next.message.contains('confirm')) {
              // Error específico de email no confirmado
              showDialog<void>(
                context: context,
                builder: (BuildContext dialogContext) => AlertDialog(
                  icon: const Icon(Icons.email_outlined,
                      size: 48, color: Colors.orange),
                  title: const Text('Correo no confirmado'),
                  content: const Text(
                    'Tu cuenta aún no ha sido activada.\n\n'
                        'Revisa tu bandeja de entrada (y spam) y haz clic '
                        'en el enlace de confirmación que te enviamos al registrarte.',
                  ),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Entendido'),
                    ),
                    FilledButton(
                      onPressed: () async {
                        Navigator.of(dialogContext).pop();
                        await _resendConfirmationEmail(context, ref);
                      },
                      child: const Text('Reenviar correo'),
                    ),
                  ],
                ),
              );
            } else {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(next.message)));
            }
          }
        });

    final AuthState authState = ref.watch(authControllerProvider);
    final bool isLoading = authState is AuthLoading;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Iniciar sesión',
                    style: Theme.of(context).textTheme.displayLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Accede a tu panel administrativo',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AuthFormField(
                    label: 'Correo electrónico',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined,
                    validator: Validators.email,
                    autofillHints: const <String>[AutofillHints.email],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthFormField(
                    label: 'Contraseña',
                    controller: _passwordController,
                    isPassword: true,
                    prefixIcon: Icons.lock_outline_rounded,
                    validator: Validators.password,
                    autofillHints: const <String>[AutofillHints.password],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Entrar',
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _submit,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextButton(
                    onPressed:
                        isLoading ? null : () => context.go(AppRoutes.register),
                    child: const Text('¿No tienes cuenta? Regístrate'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
