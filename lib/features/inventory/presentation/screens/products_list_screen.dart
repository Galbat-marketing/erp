import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/inventory_product.dart';
import '../providers/inventory_providers.dart';
import '../widgets/product_tile.dart';

class ProductsListScreen extends ConsumerStatefulWidget {
  const ProductsListScreen({super.key, this.onlyLowStock = false});

  final bool onlyLowStock;

  @override
  ConsumerState<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends ConsumerState<ProductsListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<InventoryProduct>> productsAsync =
    widget.onlyLowStock
        ? ref.watch(lowStockProductsProvider)
        : ref.watch(inventoryProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.onlyLowStock ? 'Productos con bajo stock' : 'Productos'),
      ),
      floatingActionButton: widget.onlyLowStock
          ? null
          : FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.productForm),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo producto'),
      ),
      body: Column(
        children: <Widget>[
          if (!widget.onlyLowStock)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar por nombre o SKU...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (String v) => setState(() => _query = v.toLowerCase()),
              ),
            ),
          Expanded(
            child: productsAsync.when(
              loading: () => const LoadingIndicator(),
              error: (Object error, StackTrace stackTrace) => ErrorView(
                message: 'No se pudieron cargar los productos.',
                onRetry: () => ref.invalidate(inventoryProductsProvider),
              ),
              data: (List<InventoryProduct> products) {
                final List<InventoryProduct> filtered = _query.isEmpty
                    ? products
                    : products
                    .where((InventoryProduct p) =>
                p.name.toLowerCase().contains(_query) ||
                    p.sku.toLowerCase().contains(_query))
                    .toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No se encontraron productos.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: filtered.length,
                    itemBuilder: (BuildContext context, int index) => ProductTile(
                      product: filtered[index],
                      onTap: () => context.push(
                        AppRoutes.productEdit,
                        extra: filtered[index],
                      ),
                    ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}