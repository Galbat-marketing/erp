import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/currency.dart';
import '../../domain/entities/exchange_rate.dart';
import '../../domain/entities/financial_summary.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/entities/journal_entry_line.dart';
import '../../domain/repositories/accounting_repository.dart';
import '../datasources/accounting_remote_datasource.dart';

class AccountingRepositoryImpl implements AccountingRepository {
  AccountingRepositoryImpl(this._remote);

  final AccountingRemoteDataSource _remote;

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success<T>(await action());
    } on ServerException catch (e) {
      return Error<T>(ServerFailure(e.message));
    } on AppAuthException  catch (e) {
      return Error<T>(AuthFailure(e.message));
    } catch (_) {
      return Error<T>(const UnknownFailure());
    }
  }

  @override
  Future<Result<List<Currency>>> getCurrencies() =>
      _guard(() => _remote.getCurrencies());

  @override
  Future<Result<List<ExchangeRate>>> getLatestExchangeRates() =>
      _guard(() => _remote.getLatestExchangeRates());

  @override
  Future<Result<void>> setExchangeRate({
    required String currencyCode,
    required double rateToBase,
    required DateTime effectiveDate,
  }) {
    return _guard(() => _remote.setExchangeRate(
      currencyCode: currencyCode,
      rateToBase: rateToBase,
      effectiveDate: effectiveDate,
    ));
  }

  @override
  Future<Result<List<Account>>> getAccounts() =>
      _guard(() => _remote.getAccounts());

  @override
  Future<Result<List<JournalEntry>>> getJournalEntries({
    DateTime? from,
    DateTime? to,
    int limit = 100,
  }) {
    return _guard(
          () => _remote.getJournalEntries(from: from, to: to, limit: limit),
    );
  }

  @override
  Future<Result<String>> createJournalEntry({
    required DateTime entryDate,
    required String description,
    required String currencyCode,
    required double exchangeRate,
    required List<JournalEntryLine> lines,
    String? reference,
  }) {
    return _guard(() => _remote.createJournalEntry(
      entryDate: entryDate,
      description: description,
      currencyCode: currencyCode,
      exchangeRate: exchangeRate,
      reference: reference,
      lines: lines.map((JournalEntryLine l) => l.toRpcJson()).toList(),
    ));
  }

  @override
  Future<Result<List<AccountBalanceLine>>> getBalanceSheet(DateTime asOfDate) =>
      _guard(() => _remote.getBalanceSheet(asOfDate));

  @override
  Future<Result<List<AccountBalanceLine>>> getIncomeStatement(
      DateTime startDate,
      DateTime endDate,
      ) =>
      _guard(() => _remote.getIncomeStatement(startDate, endDate));

  @override
  Future<Result<FinancialSummary>> getFinancialSummary(
      DateTime startDate,
      DateTime endDate,
      ) =>
      _guard(() => _remote.getFinancialSummary(startDate, endDate));

  @override
  Future<Result<List<ReceivablePayable>>> getAccountsReceivable() =>
      _guard(() => _remote.getAccountsReceivable());

  @override
  Future<Result<List<ReceivablePayable>>> getAccountsPayable() =>
      _guard(() => _remote.getAccountsPayable());

  @override
  Future<Result<void>> registerReceivablePayment({
    required String receivableId,
    required double amount,
  }) {
    return _guard(() => _remote.registerReceivablePayment(
      receivableId: receivableId,
      amount: amount,
    ));
  }

  @override
  Future<Result<void>> registerPayablePayment({
    required String payableId,
    required double amount,
  }) {
    return _guard(() => _remote.registerPayablePayment(
      payableId: payableId,
      amount: amount,
    ));
  }
}