import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/role_permissions.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/role_gate.dart';
import '../../domain/entities/inventory_product.dart';
import '../providers/inventory_providers.dart';
import '../widgets/low_stock_banner.dart';
import '../widgets/product_tile.dart';

class InventoryDashboardScreen extends ConsumerWidget {
  const InventoryDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<InventoryProduct>> productsAsync =
    ref.watch(inventoryProductsProvider);
    final AsyncValue<List<InventoryProduct>> lowStockAsync =
    ref.watch(lowStockProductsProvider);

    return AppScaffold(
      title: 'Inventario',
      actions: <Widget>[
        IconButton(
          tooltip: 'Categorías y proveedores',
          icon: const Icon(Icons.category_outlined),
          onPressed: () => context.push(AppRoutes.categoriesSuppliers),
        ),
        IconButton(
          tooltip: 'Historial de movimientos',
          icon: const Icon(Icons.history_rounded),
          onPressed: () => context.push(AppRoutes.movementHistory),
        ),
      ],
      floatingActionButton: RoleGate(
        permission: Permission.manageInventory,
        child: FloatingActionButton.extended(
          onPressed: () => context.push(AppRoutes.stockMovementForm),
          icon: const Icon(Icons.swap_vert_rounded),
          label: const Text('Movimiento'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(inventoryProductsProvider);
          ref.invalidate(lowStockProductsProvider);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            lowStockAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (Object e, StackTrace s) => const SizedBox.shrink(),
              data: (List<InventoryProduct> lowStock) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: LowStockBanner(
                  products: lowStock,
                  onTap: () => context.push(AppRoutes.products, extra: true),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('Catálogo de productos', style: Theme.of(context).textTheme.titleMedium),
                RoleGate(
                  permission: Permission.manageInventory,
                  child: TextButton.icon(
                    onPressed: () => context.push(AppRoutes.productForm),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Nuevo'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            productsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: LoadingIndicator(),
              ),
              error: (Object e, StackTrace s) => ErrorView(
                message: 'No se pudieron cargar los productos.',
                onRetry: () => ref.invalidate(inventoryProductsProvider),
              ),
              data: (List<InventoryProduct> products) {
                if (products.isEmpty) {
                  return const Center(child: Text('No hay productos registrados.'));
                }
                return Column(
                  children: products
                      .take(10)
                      .map((InventoryProduct p) => ProductTile(product: p))
                      .toList(),
                );
              },
            ),
            if ((productsAsync.value?.length ?? 0) > 10)
              Center(
                child: TextButton(
                  onPressed: () => context.push(AppRoutes.products),
                  child: const Text('Ver todos los productos'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}