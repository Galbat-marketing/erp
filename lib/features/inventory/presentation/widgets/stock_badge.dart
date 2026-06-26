import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Indicador visual compacto del nivel de stock de un producto.
class StockBadge extends StatelessWidget {
  const StockBadge({
    required this.currentStock,
    required this.reorderPoint,
    required this.unitOfMeasure,
    super.key,
  });

  final double currentStock;
  final double reorderPoint;
  final String unitOfMeasure;

  @override
  Widget build(BuildContext context) {
    final bool isLow = currentStock <= reorderPoint;
    final bool isService = unitOfMeasure == 'servicio';
    final Color color = isService
        ? AppColors.neutralChart
        : (isLow ? AppColors.error : AppColors.success);

    return Chip(
      label: Text(
        isService ? 'Servicio' : '${currentStock.toStringAsFixed(0)} $unitOfMeasure',
        style: const TextStyle(fontSize: 11),
      ),
      avatar: Icon(
        isService
            ? Icons.miscellaneous_services_outlined
            : (isLow ? Icons.warning_amber_rounded : Icons.inventory_2_outlined),
        size: 14,
        color: color,
      ),
      backgroundColor: color.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: color),
      visualDensity: VisualDensity.compact,
    );
  }
}