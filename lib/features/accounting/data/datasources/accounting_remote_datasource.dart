import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exceptions.dart';
import '../models/account_model.dart';
import '../models/currency_model.dart';
import '../models/exchange_rate_model.dart';
import '../models/financial_summary_model.dart';
import '../models/journal_entry_model.dart';

class AccountingRemoteDataSource {
  AccountingRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<CurrencyModel>> getCurrencies() async {
    try {
      final List<dynamic> data = await _client
          .from('currencies')
          .select()
          .eq('is_active', true)
          .order('is_base', ascending: false);

      return data
          .map((dynamic e) => CurrencyModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar las monedas: ${e.message}');
    }
  }

  Future<List<ExchangeRateModel>> getLatestExchangeRates() async {
    try {
      // Trae la tasa más reciente por cada moneda usando `distinct on`
      // emulado con orden + agrupación en cliente, ya que postgrest no
      // soporta DISTINCT ON directamente.
      final List<dynamic> data = await _client
          .from('exchange_rates')
          .select()
          .order('currency_code')
          .order('effective_date', ascending: false);

      final Map<String, ExchangeRateModel> latestByCurrency =
      <String, ExchangeRateModel>{};
      for (final dynamic row in data) {
        final ExchangeRateModel model =
        ExchangeRateModel.fromJson(row as Map<String, dynamic>);
        latestByCurrency.putIfAbsent(model.currencyCode, () => model);
      }
      return latestByCurrency.values.toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar las tasas de cambio: ${e.message}');
    }
  }

  Future<void> setExchangeRate({
    required String currencyCode,
    required double rateToBase,
    required DateTime effectiveDate,
  }) async {
    try {
      await _client.from('exchange_rates').upsert(
        <String, dynamic>{
          'currency_code': currencyCode,
          'rate_to_base': rateToBase,
          'effective_date': effectiveDate.toIso8601String().split('T').first,
          'created_by': _client.auth.currentUser?.id,
        },
        onConflict: 'currency_code,effective_date',
      );
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo guardar la tasa de cambio: ${e.message}');
    }
  }

  Future<List<AccountModel>> getAccounts() async {
    try {
      final List<dynamic> data = await _client
          .from('accounts')
          .select()
          .eq('is_active', true)
          .order('code');

      return data
          .map((dynamic e) => AccountModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar las cuentas: ${e.message}');
    }
  }

  Future<List<JournalEntryModel>> getJournalEntries({
    DateTime? from,
    DateTime? to,
    int limit = 100,
  }) async {
    try {
      var query = _client
          .from('journal_entries')
          .select('*, journal_entry_lines(*, accounts(*))')
          .eq('is_voided', false);

      if (from != null) {
        query = query.gte('entry_date', from.toIso8601String().split('T').first);
      }
      if (to != null) {
        query = query.lte('entry_date', to.toIso8601String().split('T').first);
      }

      final List<dynamic> data =
      await query.order('entry_date', ascending: false).limit(limit);

      return data
          .map((dynamic e) =>
          JournalEntryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar los asientos: ${e.message}');
    }
  }

  Future<String> createJournalEntry({
    required DateTime entryDate,
    required String description,
    required String currencyCode,
    required double exchangeRate,
    required List<Map<String, dynamic>> lines,
    String? reference,
  }) async {
    try {
      final dynamic entryId = await _client.rpc<dynamic>(
        'create_journal_entry',
        params: <String, dynamic>{
          'p_entry_date': entryDate.toIso8601String().split('T').first,
          'p_description': description,
          'p_currency_code': currencyCode,
          'p_exchange_rate': exchangeRate,
          'p_reference': reference,
          'p_lines': lines,
        },
      );
      return entryId as String;
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo crear el asiento: ${e.message}');
    }
  }

  Future<List<AccountBalanceLineModel>> getBalanceSheet(DateTime asOfDate) async {
    try {
      final List<dynamic> data = await _client.rpc<List<dynamic>>(
        'get_balance_sheet',
        params: <String, dynamic>{
          'as_of_date': asOfDate.toIso8601String().split('T').first,
        },
      );
      return data
          .map((dynamic e) =>
          AccountBalanceLineModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo generar el balance general: ${e.message}');
    }
  }

  Future<List<AccountBalanceLineModel>> getIncomeStatement(
      DateTime startDate,
      DateTime endDate,
      ) async {
    try {
      final List<dynamic> data = await _client.rpc<List<dynamic>>(
        'get_income_statement',
        params: <String, dynamic>{
          'start_date': startDate.toIso8601String().split('T').first,
          'end_date': endDate.toIso8601String().split('T').first,
        },
      );
      return data
          .map((dynamic e) =>
          AccountBalanceLineModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo generar el estado de resultados: ${e.message}');
    }
  }

  Future<FinancialSummaryModel> getFinancialSummary(
      DateTime startDate,
      DateTime endDate,
      ) async {
    try {
      final dynamic data = await _client.rpc<dynamic>(
        'get_financial_summary',
        params: <String, dynamic>{
          'start_date': startDate.toIso8601String().split('T').first,
          'end_date': endDate.toIso8601String().split('T').first,
        },
      );
      // Las RPC que retornan `table(...)` con una sola fila vienen como
      // List<dynamic> con un elemento.
      final Map<String, dynamic> row = (data as List<dynamic>).first as Map<String, dynamic>;
      return FinancialSummaryModel.fromJson(row);
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo cargar el resumen financiero: ${e.message}');
    }
  }

  Future<List<ReceivablePayableModel>> getAccountsReceivable() async {
    try {
      final List<dynamic> data = await _client
          .from('accounts_receivable')
          .select()
          .order('due_date');

      return data
          .map((dynamic e) =>
          ReceivablePayableModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar las cuentas por cobrar: ${e.message}');
    }
  }

  Future<List<ReceivablePayableModel>> getAccountsPayable() async {
    try {
      final List<dynamic> data = await _client
          .from('accounts_payable')
          .select()
          .order('due_date');

      return data
          .map((dynamic e) =>
          ReceivablePayableModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar las cuentas por pagar: ${e.message}');
    }
  }

  Future<void> registerReceivablePayment({
    required String receivableId,
    required double amount,
  }) async {
    try {
      final Map<String, dynamic> current = await _client
          .from('accounts_receivable')
          .select('amount_paid')
          .eq('id', receivableId)
          .single();

      final double newAmountPaid =
          (current['amount_paid'] as num).toDouble() + amount;

      await _client
          .from('accounts_receivable')
          .update(<String, dynamic>{'amount_paid': newAmountPaid})
          .eq('id', receivableId);
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo registrar el cobro: ${e.message}');
    }
  }

  Future<void> registerPayablePayment({
    required String payableId,
    required double amount,
  }) async {
    try {
      final Map<String, dynamic> current = await _client
          .from('accounts_payable')
          .select('amount_paid')
          .eq('id', payableId)
          .single();

      final double newAmountPaid =
          (current['amount_paid'] as num).toDouble() + amount;

      await _client
          .from('accounts_payable')
          .update(<String, dynamic>{'amount_paid': newAmountPaid})
          .eq('id', payableId);
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo registrar el pago: ${e.message}');
    }
  }
}