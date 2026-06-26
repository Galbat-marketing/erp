import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/journal_entry.dart';

class JournalEntryTile extends StatelessWidget {
  const JournalEntryTile({required this.entry, super.key});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy');

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ExpansionTile(
        title: Text('#${entry.entryNumber} · ${entry.description}'),
        subtitle: Text(
          '${dateFormat.format(entry.entryDate)} · ${entry.currencyCode}'
              '${entry.reference != null ? ' · Ref: ${entry.reference}' : ''}',
          style: theme.textTheme.bodyMedium,
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              entry.totalDebit.toStringAsFixed(2),
              style: theme.textTheme.titleMedium,
            ),
            if (!entry.isBalanced)
              const Text(
                'Desbalanceado',
                style: TextStyle(color: AppColors.error, fontSize: 11),
              ),
          ],
        ),
        children: entry.lines.map((line) {
          return ListTile(
            dense: true,
            title: Text(line.account?.displayLabel ?? line.accountId),
            subtitle: line.memo != null ? Text(line.memo!) : null,
            trailing: Text(
              line.isDebit
                  ? 'Debe ${line.debit.toStringAsFixed(2)}'
                  : 'Haber ${line.credit.toStringAsFixed(2)}',
              style: TextStyle(
                color: line.isDebit ? AppColors.info : AppColors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}