import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/movement_type.dart';
import '../../domain/entities/stock_movement.dart';

class MovementTile extends StatelessWidget {
  const MovementTile({required this.movement, super.key});

  final StockMovement movement;

  @override
  Widget build(BuildContext context) {
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final bool increases = movement.movementType.increasesStock;
    final Color color = increases ? AppColors.success : AppColors.error;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          increases ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
          color: color,
        ),
        title: Text(movement.productName ?? movement.productId),
        subtitle: Text(
          '${movement.movementType.displayName} · ${dateFormat.format(movement.createdAt)}'
              '${movement.performedByName != null ? ' · ${movement.performedByName}' : ''}',
        ),
        trailing: Text(
          '${increases ? '+' : '-'}${movement.quantity.toStringAsFixed(0)}',
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }
}