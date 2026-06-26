import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_form_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authControllerProvider.notifier).signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          fullName: _nameController.text.trim(),
        );
  }
  void _showEmailVerificationDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        icon: const Icon(Icons.mark_email_unread_outlined,
            size: 48, color: Colors.blue),
        title: const Text('Revisa tu correo'),
        content: const Text(
          'Te hemos enviado un enlace de confirmación.\n\n'
              'Abre tu correo electrónico y haz clic en el enlace '
              'para activar tu cuenta. Después podrás iniciar sesión.',
        ),
        actions: <Widget>[
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go(AppRoutes.login);
            },
            child: const Text('Ir al login'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authControllerProvider,
            (AuthState? previous, AuthState next) {
          if (next is AuthFailureState) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(next.message)));
          }
           if (next is AuthUnauthenticated && previous is AuthLoading) {
            _showEmailVerificationDialog(context);
          }
        });

    final AuthState authState = ref.watch(authControllerProvider);
    final bool isLoading = authState is AuthLoading;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.login)),
      ),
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
                    'Crear cuenta',
                    style: Theme.of(context).textTheme.displayLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'El rol inicial será "usuario"; un administrador '
                    'podrá elevarlo después.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AuthFormField(
                    label: 'Nombre completo',
                    controller: _nameController,
                    prefixIcon: Icons.person_outline_rounded,
                    validator: (String? v) =>
                        Validators.required(v, field: 'El nombre'),
                    autofillHints: const <String>[AutofillHints.name],
                  ),
                  const SizedBox(height: AppSpacing.md),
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
                    autofillHints: const <String>[AutofillHints.newPassword],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AuthFormField(
                    label: 'Confirmar contraseña',
                    controller: _confirmController,
                    isPassword: true,
                    prefixIcon: Icons.lock_outline_rounded,
                    validator: (String? value) {
                      if (value != _passwordController.text) {
                        return 'Las contraseñas no coinciden.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: 'Registrarme',
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _submit,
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
