import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/customer.dart';
import '../providers/sales_providers.dart';
import '../widgets/customer_tile.dart';

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Customer>> customersAsync = ref.watch(customersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Clientes y prospectos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.customerForm),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Nuevo cliente'),
      ),
      body: customersAsync.when(
        loading: () => const LoadingIndicator(),
        error: (Object error, StackTrace stackTrace) => ErrorView(
          message: 'No se pudieron cargar los clientes.',
          onRetry: () => ref.invalidate(customersProvider),
        ),
        data: (List<Customer> customers) {
          if (customers.isEmpty) {
            return const Center(child: Text('Aún no hay clientes registrados.'));
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(customersProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: customers.length,
              itemBuilder: (BuildContext context, int index) =>
                  CustomerTile(customer: customers[index]),
            ),
          );
        },
      ),
    );
  }
}