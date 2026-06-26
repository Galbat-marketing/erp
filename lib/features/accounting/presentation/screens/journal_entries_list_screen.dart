import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/journal_entry.dart';
import '../providers/accounting_providers.dart';
import '../widgets/journal_entry_tile.dart';

class JournalEntriesListScreen extends ConsumerWidget {
  const JournalEntriesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<JournalEntry>> entriesAsync =
    ref.watch(journalEntriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Asientos contables')),
      body: entriesAsync.when(
        loading: () => const LoadingIndicator(),
        error: (Object error, StackTrace stackTrace) => ErrorView(
          message: 'No se pudieron cargar los asientos.',
          onRetry: () => ref.invalidate(journalEntriesProvider),
        ),
        data: (List<JournalEntry> entries) {
          if (entries.isEmpty) {
            return const Center(child: Text('No hay asientos en este periodo.'));
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(journalEntriesProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: entries.length,
              itemBuilder: (BuildContext context, int index) =>
                  JournalEntryTile(entry: entries[index]),
            ),
          );
        },
      ),
    );
  }
}