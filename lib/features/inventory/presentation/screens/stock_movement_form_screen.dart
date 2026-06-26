import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/inventory_product.dart';
import '../../domain/entities/movement_type.dart';
import '../providers/inventory_providers.dart';

class StockMovementFormScreen extends ConsumerStatefulWidget {
  const StockMovementFormScreen({super.key});

  @override
  ConsumerState<StockMovementFormScreen> createState() =>
      _StockMovementFormScreenState();
}

class _StockMovementFormScreenState extends ConsumerState<StockMovementFormScreen> {
  String? _productId;
  MovementType _movementType = MovementType.entrada;
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitCostController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _quantityController.dispose();
    _unitCostController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_productId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un producto.')),
      );
      return;
    }
    final double? quantity = double.tryParse(_quantityController.text.replaceAll(',', '.'));
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa una cantidad válida.')),
      );
      return;
    }

    await ref.read(stockMovementFormControllerProvider.notifier).submit(
      productId: _productId!,
      movementType: _movementType,
      quantity: quantity,
      unitCost: double.tryParse(_unitCostController.text.replaceAll(',', '.')),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<StockMovementFormState>(stockMovementFormControllerProvider,
            (StockMovementFormState? previous, StockMovementFormState next) {
          if (next is StockMovementFormSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Movimiento registrado correctamente.')),
            );
            context.pop();
          } else if (next is StockMovementFormError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next.message)));
          }
        });

    final AsyncValue<List<InventoryProduct>> productsAsync =
    ref.watch(inventoryProductsProvider);
    final StockMovementFormState formState =
    ref.watch(stockMovementFormControllerProvider);
    final bool isSubmitting = formState is StockMovementFormSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Movimiento de inventario')),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object e, StackTrace s) => Center(child: Text('Error: $e')),
        data: (List<InventoryProduct> products) {
          final List<InventoryProduct> physicalProducts =
          products.where((InventoryProduct p) => !p.isService).toList();

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              DropdownButtonFormField<String>(
                initialValue: _productId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Producto'),
                items: physicalProducts
                    .map((InventoryProduct p) => DropdownMenuItem<String>(
                  value: p.id,
                  child: Text(
                    '${p.displayLabel} (stock: ${p.currentStock.toStringAsFixed(0)})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ))
                    .toList(),
                onChanged: (String? v) => setState(() => _productId = v),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<MovementType>(
                initialValue: _movementType,
                decoration: const InputDecoration(labelText: 'Tipo de movimiento'),
                items: MovementType.values
                    .where((MovementType t) => t != MovementType.venta) // venta es automática
                    .map((MovementType t) =>
                    DropdownMenuItem<MovementType>(value: t, child: Text(t.displayName)))
                    .toList(),
                onChanged: (MovementType? v) =>
                    setState(() => _movementType = v ?? _movementType),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Cantidad',
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Costo unitario (opcional)',
                controller: _unitCostController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(label: 'Notas (opcional)', controller: _notesController),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Registrar movimiento',
                isLoading: isSubmitting,
                onPressed: isSubmitting ? null : _submit,
              ),
            ],
          );
        },
      ),
    );
  }
}