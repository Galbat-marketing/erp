import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../accounting/presentation/providers/accounting_providers.dart'
    show currenciesProvider;
import '../../domain/entities/category.dart';
import '../../domain/entities/inventory_product.dart';
import '../../domain/entities/supplier.dart';
import '../providers/inventory_providers.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.product});

  /// Si se pasa un producto, el formulario entra en modo edición.
  final InventoryProduct? product;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _skuController;
  late final TextEditingController _nameController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _costPriceController;
  late final TextEditingController _reorderPointController;
  late final TextEditingController _initialStockController;
  late String _unitOfMeasure;
  String? _currencyCode;
  String? _categoryId;
  String? _supplierId;
  bool _isDeleting = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final InventoryProduct? p = widget.product;
    _skuController = TextEditingController(text: p?.sku ?? '');
    _nameController = TextEditingController(text: p?.name ?? '');
    _unitPriceController =
        TextEditingController(text: p?.unitPrice.toString() ?? '');
    _costPriceController =
        TextEditingController(text: p?.costPrice.toString() ?? '');
    _reorderPointController =
        TextEditingController(text: p?.reorderPoint.toString() ?? '5');
    _initialStockController = TextEditingController(text: '0');
    _unitOfMeasure = p?.unitOfMeasure ?? 'unidad';
    _currencyCode = p?.currencyCode;
    _categoryId = p?.categoryId;
    _supplierId = p?.supplierId;
  }

  @override
  void dispose() {
    _skuController.dispose();
    _nameController.dispose();
    _unitPriceController.dispose();
    _costPriceController.dispose();
    _reorderPointController.dispose();
    _initialStockController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final double unitPrice =
        double.tryParse(_unitPriceController.text.replaceAll(',', '.')) ?? 0;
    final double costPrice =
        double.tryParse(_costPriceController.text.replaceAll(',', '.')) ?? 0;
    final double reorderPoint =
        double.tryParse(_reorderPointController.text.replaceAll(',', '.')) ?? 0;

    if (_isEditing) {
      // Modo edición
      setState(() {});
      try {
        await ref.read(inventoryRemoteDataSourceProvider).updateProduct(
          id: widget.product!.id,
          sku: _skuController.text.trim(),
          name: _nameController.text.trim(),
          unitPrice: unitPrice,
          costPrice: costPrice,
          currencyCode: _currencyCode!,
          unitOfMeasure: _unitOfMeasure,
          reorderPoint: reorderPoint,
          categoryId: _categoryId,
          supplierId: _supplierId,
        );
        ref.invalidate(inventoryProductsProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Producto actualizado correctamente.')),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    } else {
      // Modo creación
      await ref.read(productFormControllerProvider.notifier).submit(
        sku: _skuController.text.trim(),
        name: _nameController.text.trim(),
        unitPrice: unitPrice,
        costPrice: costPrice,
        currencyCode: _currencyCode!,
        unitOfMeasure: _unitOfMeasure,
        reorderPoint: reorderPoint,
        categoryId: _categoryId,
        supplierId: _supplierId,
        initialStock: double.tryParse(
            _initialStockController.text.replaceAll(',', '.')) ??
            0,
      );
    }
  }

  Future<void> _delete() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Eliminar "${widget.product!.name}"?\n'
              'El producto se desactivará (no se borrará del historial).',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _isDeleting = true);
    try {
      await ref
          .read(inventoryRemoteDataSourceProvider)
          .deleteProduct(widget.product!.id);
      ref.invalidate(inventoryProductsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto eliminado.')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ProductFormState>(productFormControllerProvider,
            (ProductFormState? previous, ProductFormState next) {
          if (next is ProductFormSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Producto creado correctamente.')),
            );
            context.pop();
          } else if (next is ProductFormError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(next.message)));
          }
        });

    final AsyncValue<List<Category>> categoriesAsync =
    ref.watch(inventoryCategoriesProvider);
    final AsyncValue<List<Supplier>> suppliersAsync =
    ref.watch(suppliersProvider);
    final AsyncValue currenciesAsync = ref.watch(currenciesProvider);
    final ProductFormState formState =
    ref.watch(productFormControllerProvider);
    final bool isSubmitting = formState is ProductFormSubmitting;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar producto' : 'Nuevo producto'),
        actions: _isEditing
            ? <Widget>[
          IconButton(
            tooltip: 'Eliminar producto',
            icon: const Icon(Icons.delete_outline_rounded,
                color: Colors.red),
            onPressed: _isDeleting ? null : _delete,
          ),
        ]
            : null,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            AppTextField(
              label: 'SKU',
              controller: _skuController,
              validator: (String? v) =>
                  Validators.required(v, field: 'El SKU'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Nombre del producto',
              controller: _nameController,
              validator: (String? v) =>
                  Validators.required(v, field: 'El nombre'),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppTextField(
                    label: 'Precio de venta',
                    controller: _unitPriceController,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    validator: (String? v) =>
                        Validators.positiveNumber(v, field: 'El precio'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppTextField(
                    label: 'Costo',
                    controller: _costPriceController,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    validator: (String? v) =>
                        Validators.positiveNumber(v, field: 'El costo'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            currenciesAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (Object e, StackTrace s) =>
                  Text('Error al cargar monedas: $e'),
              data: (dynamic currencies) =>
                  DropdownButtonFormField<String>(
                    value: _currencyCode,
                    decoration: const InputDecoration(labelText: 'Moneda'),
                    items: (currencies as List)
                        .map((dynamic c) => DropdownMenuItem<String>(
                      value: c.code as String,
                      child: Text(c.code as String),
                    ))
                        .toList(),
                    onChanged: (String? v) =>
                        setState(() => _currencyCode = v),
                    validator: (String? v) =>
                    v == null ? 'Selecciona una moneda.' : null,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              value: _unitOfMeasure,
              decoration:
              const InputDecoration(labelText: 'Unidad de medida'),
              items: const <DropdownMenuItem<String>>[
                DropdownMenuItem<String>(
                    value: 'unidad', child: Text('Unidad')),
                DropdownMenuItem<String>(
                    value: 'kg', child: Text('Kilogramo')),
                DropdownMenuItem<String>(
                    value: 'litro', child: Text('Litro')),
                DropdownMenuItem<String>(
                    value: 'caja', child: Text('Caja')),
                DropdownMenuItem<String>(
                    value: 'servicio',
                    child: Text('Servicio (sin stock)')),
              ],
              onChanged: (String? v) =>
                  setState(() => _unitOfMeasure = v ?? 'unidad'),
            ),
            const SizedBox(height: AppSpacing.md),
            if (_unitOfMeasure != 'servicio') ...<Widget>[
              Row(
                children: <Widget>[
                  if (!_isEditing)
                    Expanded(
                      child: AppTextField(
                        label: 'Stock inicial',
                        controller: _initialStockController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                      ),
                    ),
                  if (!_isEditing) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppTextField(
                      label: 'Punto de reorden',
                      controller: _reorderPointController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            categoriesAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (Object e, StackTrace s) =>
                  Text('Error al cargar categorías: $e'),
              data: (List<Category> categories) =>
                  DropdownButtonFormField<String>(
                    value: _categoryId,
                    decoration: const InputDecoration(
                        labelText: 'Categoría (opcional)'),
                    items: categories
                        .map((Category c) => DropdownMenuItem<String>(
                        value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (String? v) =>
                        setState(() => _categoryId = v),
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            suppliersAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (Object e, StackTrace s) =>
                  Text('Error al cargar proveedores: $e'),
              data: (List<Supplier> suppliers) =>
                  DropdownButtonFormField<String>(
                    value: _supplierId,
                    decoration: const InputDecoration(
                        labelText: 'Proveedor (opcional)'),
                    items: suppliers
                        .map((Supplier s) => DropdownMenuItem<String>(
                        value: s.id, child: Text(s.name)))
                        .toList(),
                    onChanged: (String? v) =>
                        setState(() => _supplierId = v),
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: _isEditing ? 'Guardar cambios' : 'Crear producto',
              isLoading: isSubmitting || _isDeleting,
              onPressed: isSubmitting || _isDeleting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}