import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/product_ref.dart';

/// Fila editable de un producto dentro del formulario de venta.
class SaleItemRow extends StatelessWidget {
  const SaleItemRow({
    required this.products,
    required this.selectedProductId,
    required this.quantityController,
    required this.priceController,
    required this.onProductChanged,
    required this.onRemove,
    super.key,
  });

  final List<ProductRef> products;
  final String? selectedProductId;
  final TextEditingController quantityController;
  final TextEditingController priceController;
  final ValueChanged<String?> onProductChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: <Widget>[
            DropdownButtonFormField<String>(
              initialValue: selectedProductId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Producto'),
              items: products
                  .map(
                    (ProductRef p) => DropdownMenuItem<String>(
                  value: p.id,
                  child: Text(
                    '${p.displayLabel} · ${p.currencyCode} ${p.unitPrice.toStringAsFixed(2)}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
                  .toList(),
              onChanged: onProductChanged,
              validator: (String? v) => v == null ? 'Selecciona un producto.' : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppTextField(
                    label: 'Cantidad',
                    controller: quantityController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppTextField(
                    label: 'Precio unitario',
                    controller: priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: onRemove,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}