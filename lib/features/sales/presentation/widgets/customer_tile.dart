import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_status.dart';

class CustomerTile extends StatelessWidget {
  const CustomerTile({required this.customer, super.key, this.onTap});

  final Customer customer;
  final VoidCallback? onTap;

  Color _statusColor(CustomerStatus status) {
    switch (status) {
      case CustomerStatus.activo:
        return AppColors.success;
      case CustomerStatus.prospecto:
        return AppColors.info;
      case CustomerStatus.inactivo:
        return AppColors.neutralChart;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _statusColor(customer.status).withValues(alpha: 0.15),
          child: Text(
            customer.fullName.isNotEmpty ? customer.fullName[0].toUpperCase() : '?',
            style: TextStyle(color: _statusColor(customer.status)),
          ),
        ),
        title: Text(customer.fullName),
        subtitle: Text(
          <String?>[customer.email, customer.phone]
              .where((String? s) => s != null && s.isNotEmpty)
              .join(' · '),
        ),
        trailing: Chip(
          label: Text(customer.status.displayName, style: const TextStyle(fontSize: 11)),
          backgroundColor: _statusColor(customer.status).withValues(alpha: 0.15),
          labelStyle: TextStyle(color: _statusColor(customer.status)),
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}