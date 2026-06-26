import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/inventory_product.dart';
import 'stock_badge.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({required this.product, super.key, this.onTap});

  final InventoryProduct product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        onTap: onTap,
        // isThreeLine da más alto al ListTile para que quepa el trailing
        isThreeLine: true,
        title: Text(product.displayLabel),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (product.categoryName != null || product.supplierName != null)
              Text(
                <String?>[product.categoryName, product.supplierName]
                    .where((String? s) => s != null && s.isNotEmpty)
                    .join(' · '),
                style: theme.textTheme.bodyMedium,
              ),
            const SizedBox(height: 4),
            StockBadge(
              currentStock: product.currentStock,
              reorderPoint: product.reorderPoint,
              unitOfMeasure: product.unitOfMeasure,
            ),
          ],
        ),
        // Trailing solo con el precio, sin columna que desborde
        trailing: Text(
          '${product.currencyCode}\n${product.unitPrice.toStringAsFixed(2)}',
          textAlign: TextAlign.end,
          style: theme.textTheme.titleMedium,
        ),
      ),
    );
  }
}