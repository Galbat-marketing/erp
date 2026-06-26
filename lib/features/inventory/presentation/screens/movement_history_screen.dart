import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/stock_movement.dart';
import '../providers/inventory_providers.dart';
import '../widgets/movement_tile.dart';

class MovementHistoryScreen extends ConsumerWidget {
  const MovementHistoryScreen({super.key, this.productId});

  final String? productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<StockMovement>> movementsAsync =
    ref.watch(movementHistoryProvider(productId));

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de movimientos')),
      body: movementsAsync.when(
        loading: () => const LoadingIndicator(),
        error: (Object error, StackTrace stackTrace) => ErrorView(
          message: 'No se pudo cargar el historial.',
          onRetry: () => ref.invalidate(movementHistoryProvider(productId)),
        ),
        data: (List<StockMovement> movements) {
          if (movements.isEmpty) {
            return const Center(child: Text('No hay movimientos registrados.'));
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(movementHistoryProvider(productId)),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: movements.length,
              itemBuilder: (BuildContext context, int index) =>
                  MovementTile(movement: movements[index]),
            ),
          );
        },
      ),
    );
  }
}