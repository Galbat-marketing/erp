import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/sale.dart';

class SaleTile extends StatelessWidget {
  const SaleTile({required this.sale, super.key, this.onTap});

  final Sale sale;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
    final ThemeData theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        title: Text('#${sale.saleNumber} · ${sale.customerName ?? sale.customerId}'),
        subtitle: Text(
          '${dateFormat.format(sale.saleDate)} · ${sale.sellerName ?? ''} · '
              '${sale.paymentMethod.displayName}',
          style: theme.textTheme.bodyMedium,
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              '${sale.currencyCode} ${sale.total.toStringAsFixed(2)}',
              style: theme.textTheme.titleMedium,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: sale.isPaid
                    ? AppColors.success.withValues(alpha: 0.15)
                    : Colors.orange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                sale.isPaid ? 'Pagada' : 'Pendiente',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: sale.isPaid ? AppColors.success : Colors.orange,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}