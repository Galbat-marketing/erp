import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/supplier.dart';
import '../providers/inventory_providers.dart';

class CategoriesSuppliersScreen extends ConsumerWidget {
  const CategoriesSuppliersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Categorías y proveedores'),
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: 'Categorías'),
              Tab(text: 'Proveedores'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            _CategoriesTab(),
            _SuppliersTab(),
          ],
        ),
      ),
    );
  }
}

// ─── Tab Categorías ───────────────────────────────────────────────────────────

class _CategoriesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Category>> categoriesAsync =
    ref.watch(inventoryCategoriesProvider);

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: ElevatedButton.icon(
            onPressed: () => _showCategoryForm(context, ref),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Nueva categoría'),
          ),
        ),
        Expanded(
          child: categoriesAsync.when(
            loading: () => const LoadingIndicator(),
            error: (Object e, StackTrace s) => ErrorView(
              message: 'No se pudieron cargar las categorías.',
              onRetry: () => ref.invalidate(inventoryCategoriesProvider),
            ),
            data: (List<Category> categories) => categories.isEmpty
                ? const Center(child: Text('No hay categorías registradas.'))
                : ListView.separated(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (BuildContext context, int index) {
                final Category c = categories[index];
                return ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text(c.name),
                  subtitle: c.description != null
                      ? Text(c.description!)
                      : null,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _showCategoryForm(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(

      context: context,
      isScrollControlled: true,
      builder: (_) => _CategoryForm(onSaved: () {
        ref.invalidate(inventoryCategoriesProvider);
      }),
    );
  }
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({required this.onSaved});

  final VoidCallback onSaved;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(inventoryRemoteDataSourceProvider).createCategory(
        name: _nameController.text.trim(),
        description: _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
      );
      widget.onSaved();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom+50,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Nueva categoría',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Nombre',
              controller: _nameController,
              validator: (String? v) =>
                  Validators.required(v, field: 'El nombre'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Descripción (opcional)',
              controller: _descController,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Guardar categoría',
              isLoading: _loading,
              onPressed: _loading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Tab Proveedores ──────────────────────────────────────────────────────────

class _SuppliersTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Supplier>> suppliersAsync =
    ref.watch(suppliersProvider);

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: ElevatedButton.icon(
            onPressed: () => _showSupplierForm(context, ref),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Nuevo proveedor'),
          ),
        ),
        Expanded(
          child: suppliersAsync.when(
            loading: () => const LoadingIndicator(),
            error: (Object e, StackTrace s) => ErrorView(
              message: 'No se pudieron cargar los proveedores.',
              onRetry: () => ref.invalidate(suppliersProvider),
            ),
            data: (List<Supplier> suppliers) => suppliers.isEmpty
                ? const Center(child: Text('No hay proveedores registrados.'))
                : ListView.separated(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md),
              itemCount: suppliers.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (BuildContext context, int index) {
                final Supplier s = suppliers[index];
                return ListTile(
                  leading: const Icon(Icons.local_shipping_outlined),
                  title: Text(s.name),
                  subtitle: Text(
                    <String?>[s.contactName, s.email, s.phone]
                        .where(
                            (String? v) => v != null && v.isNotEmpty)
                        .join(' · '),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _showSupplierForm(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SupplierForm(onSaved: () {
        ref.invalidate(suppliersProvider);
      }),
    );
  }
}

class _SupplierForm extends ConsumerStatefulWidget {
  const _SupplierForm({required this.onSaved});

  final VoidCallback onSaved;

  @override
  ConsumerState<_SupplierForm> createState() => _SupplierFormState();
}

class _SupplierFormState extends ConsumerState<_SupplierForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _taxIdController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _taxIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(inventoryRemoteDataSourceProvider).createSupplier(
        name: _nameController.text.trim(),
        contactName: _contactController.text.trim().isEmpty
            ? null
            : _contactController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        taxId: _taxIdController.text.trim().isEmpty
            ? null
            : _taxIdController.text.trim(),
      );
      widget.onSaved();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom+50,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Nuevo proveedor',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Nombre / Razón social',
              controller: _nameController,
              validator: (String? v) =>
                  Validators.required(v, field: 'El nombre'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
                label: 'Contacto', controller: _contactController),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Correo electrónico',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
                label: 'Teléfono', controller: _phoneController),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
                label: 'Dirección', controller: _addressController),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
                label: 'RFC / NIT / RUC', controller: _taxIdController),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Guardar proveedor',
              isLoading: _loading,
              onPressed: _loading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}