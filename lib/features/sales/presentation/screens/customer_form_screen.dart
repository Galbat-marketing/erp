import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/customer_status.dart';
import '../providers/sales_providers.dart';

class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({super.key});

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _taxIdController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  CustomerStatus _status = CustomerStatus.prospecto;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _taxIdController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(customerFormControllerProvider.notifier).submit(
      fullName: _nameController.text,
      email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      taxId: _taxIdController.text.trim().isEmpty ? null : _taxIdController.text.trim(),
      address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      status: _status,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CustomerFormState>(customerFormControllerProvider,
            (CustomerFormState? previous, CustomerFormState next) {
          if (next is CustomerFormSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cliente creado correctamente.')),
            );
            context.pop();
          } else if (next is CustomerFormError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next.message)));
          }
        });

    final CustomerFormState formState = ref.watch(customerFormControllerProvider);
    final bool isSubmitting = formState is CustomerFormSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo cliente')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            AppTextField(
              label: 'Nombre completo / Razón social',
              controller: _nameController,
              validator: (String? v) => Validators.required(v, field: 'El nombre'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Correo electrónico',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Teléfono', controller: _phoneController),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'RFC / NIT / RUC', controller: _taxIdController),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Dirección', controller: _addressController),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<CustomerStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Estado'),
              items: CustomerStatus.values
                  .map((CustomerStatus s) =>
                  DropdownMenuItem<CustomerStatus>(value: s, child: Text(s.displayName)))
                  .toList(),
              onChanged: (CustomerStatus? v) => setState(() => _status = v ?? _status),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Notas', controller: _notesController),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Guardar cliente',
              isLoading: isSubmitting,
              onPressed: isSubmitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}