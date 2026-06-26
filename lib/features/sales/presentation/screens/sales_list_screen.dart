import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/sale.dart';
import '../providers/sales_providers.dart';
import '../widgets/sale_tile.dart';

class SalesListScreen extends ConsumerWidget {
  const SalesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Sale>> salesAsync = ref.watch(salesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ventas')),
      body: salesAsync.when(
        loading: () => const LoadingIndicator(),
        error: (Object error, StackTrace stackTrace) => ErrorView(
          message: 'No se pudieron cargar las ventas.',
          onRetry: () => ref.invalidate(salesProvider),
        ),
        data: (List<Sale> sales) {
          if (sales.isEmpty) {
            return const Center(child: Text('No hay ventas en este periodo.'));
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(salesProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: sales.length,
              itemBuilder: (BuildContext context, int index) {
                final Sale sale = sales[index];
                return SaleTile(
                  sale: sale,
                  onTap: () => context.push(
                    AppRoutes.saleDetail.replaceFirst(':id', sale.id),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}