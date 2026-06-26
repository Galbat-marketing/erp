import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:collection/collection.dart';
import 'package:newerp/features/accounting/domain/entities/exchange_rate.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/currency.dart';
import '../../domain/entities/journal_entry_line.dart';
import '../providers/accounting_providers.dart';
import '../widgets/account_picker.dart';
import '../widgets/currency_selector.dart';

class _DraftLine {
  _DraftLine();
  String? accountId;
  final TextEditingController amountController = TextEditingController();
  bool isDebit = true;
  final TextEditingController memoController = TextEditingController();

  void dispose() {
    amountController.dispose();
    memoController.dispose();
  }
}

class JournalEntryFormScreen extends ConsumerStatefulWidget {
  const JournalEntryFormScreen({super.key});

  @override
  ConsumerState<JournalEntryFormScreen> createState() =>
      _JournalEntryFormScreenState();
}

class _JournalEntryFormScreenState extends ConsumerState<JournalEntryFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  DateTime _entryDate = DateTime.now();
  String? _currencyCode;
  final List<_DraftLine> _lines = <_DraftLine>[_DraftLine(), _DraftLine()];

  @override
  void dispose() {
    _descriptionController.dispose();
    _referenceController.dispose();
    for (final _DraftLine line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  double get _totalDebit => _lines
      .where((_DraftLine l) => l.isDebit)
      .fold<double>(0, (double sum, _DraftLine l) =>
  sum + (double.tryParse(l.amountController.text.replaceAll(',', '.')) ?? 0));

  double get _totalCredit => _lines
      .where((_DraftLine l) => !l.isDebit)
      .fold<double>(0, (double sum, _DraftLine l) =>
  sum + (double.tryParse(l.amountController.text.replaceAll(',', '.')) ?? 0));

  bool get _isBalanced => (_totalDebit - _totalCredit).abs() < 0.005 && _totalDebit > 0;

  void _addLine() => setState(() => _lines.add(_DraftLine()));

  void _removeLine(int index) {
    if (_lines.length <= 2) return;
    setState(() {
      _lines[index].dispose();
      _lines.removeAt(index);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isBalanced) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El debe y el haber deben ser iguales.')),
      );
      return;
    }

    final List<ExchangeRate> rates = ref.read(exchangeRatesProvider).value ?? <ExchangeRate>[];
    final List<Currency> currencies = ref.read(currenciesProvider).value ?? <Currency>[];
    final Currency? selectedCurrency =
        currencies.where((Currency c) => c.code == _currencyCode).firstOrNull;

    final double exchangeRate = (selectedCurrency?.isBase ?? false)
        ? 1.0
        : (rates.where((ExchangeRate r) => r.currencyCode == _currencyCode).firstOrNull?.rateToBase ?? 1.0);

    final List<JournalEntryLine> lines = _lines.map((_DraftLine l) {
      final double amount = double.tryParse(l.amountController.text.replaceAll(',', '.')) ?? 0;
      return JournalEntryLine(
        accountId: l.accountId!,
        debit: l.isDebit ? amount : 0,
        credit: l.isDebit ? 0 : amount,
        memo: l.memoController.text.trim().isEmpty ? null : l.memoController.text.trim(),
      );
    }).toList();

    await ref.read(journalEntryFormControllerProvider.notifier).submit(
      entryDate: _entryDate,
      description: _descriptionController.text.trim(),
      currencyCode: _currencyCode!,
      exchangeRate: exchangeRate,
      lines: lines,
      reference: _referenceController.text.trim().isEmpty
          ? null
          : _referenceController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<JournalEntryFormState>(journalEntryFormControllerProvider,
            (JournalEntryFormState? previous, JournalEntryFormState next) {
          if (next is JournalEntryFormSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Asiento registrado correctamente.')),
            );
            context.pop();
          } else if (next is JournalEntryFormError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(next.message)),
            );
          }
        });

    final AsyncValue<List<Account>> accountsAsync = ref.watch(accountsProvider);
    final AsyncValue<List<Currency>> currenciesAsync = ref.watch(currenciesProvider);
    final JournalEntryFormState formState = ref.watch(journalEntryFormControllerProvider);
    final bool isSubmitting = formState is JournalEntryFormSubmitting;

    return Scaffold(

      appBar: AppBar(title: const Text('Nuevo asiento contable')),
      body: accountsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object e, StackTrace s) => Center(child: Text('Error: $e')),
        data: (List<Account> accounts) => currenciesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object e, StackTrace s) => Center(child: Text('Error: $e')),
          data: (List<Currency> currencies) => Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom+50,),
              children: <Widget>[
                AppTextField(
                  label: 'Descripción',
                  controller: _descriptionController,
                  validator: (String? v) => Validators.required(v, field: 'La descripción'),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 1,
                      child: InkWell(
                        onTap: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: _entryDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _entryDate = picked);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Fecha'),
                          child: Text(
                            '${_entryDate.day}/${_entryDate.month}/${_entryDate.year}',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),

                    Expanded(
                      flex: 1,
                      child: CurrencySelector(
                        currencies: currencies,
                        selected: _currencyCode,
                        onChanged: (String? v) => setState(() => _currencyCode = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Referencia (opcional)',
                  controller: _referenceController,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Líneas del asiento', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                ..._lines.asMap().entries.map((MapEntry<int, _DraftLine> entry) {
                  final int index = entry.key;
                  final _DraftLine line = entry.value;
                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        children: <Widget>[
                          AccountPicker(
                            accounts: accounts,
                            selected: line.accountId,
                            onChanged: (String? v) => setState(() => line.accountId = v),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: AppTextField(
                                  label: 'Monto',
                                  controller: line.amountController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  validator: (String? v) =>
                                      Validators.positiveNumber(v, field: 'El monto'),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              SegmentedButton<bool>(
                                segments: const <ButtonSegment<bool>>[
                                  ButtonSegment<bool>(value: true, label: Text('Debe')),
                                  ButtonSegment<bool>(value: false, label: Text('Haber')),
                                ],
                                selected: <bool>{line.isDebit},
                                onSelectionChanged: (Set<bool> v) =>
                                    setState(() => line.isDebit = v.first),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: _lines.length > 2 ? () => _removeLine(index) : null,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppTextField(
                            label: 'Nota (opcional)',
                            controller: line.memoController,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                OutlinedButton.icon(
                  onPressed: _addLine,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Agregar línea'),
                ),
                const SizedBox(height: AppSpacing.lg),
                Card(
                  color: _isBalanced
                      ? const Color(0xFFACF1B1)
                      : const Color(0xFFEF8895),

                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text('Debe: ${_totalDebit.toStringAsFixed(2)}'),
                        Text('Haber: ${_totalCredit.toStringAsFixed(2)}'),
                        Icon(
                          _isBalanced ? Icons.check_circle_outline : Icons.error_outline,
                          color: _isBalanced ? Colors.green : Colors.red,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Guardar asiento',
                  isLoading: isSubmitting,
                  onPressed: isSubmitting ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}