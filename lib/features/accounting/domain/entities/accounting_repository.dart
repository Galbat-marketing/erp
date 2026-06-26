import '../../../../core/utils/result.dart';
import '../entities/account.dart';
import '../entities/currency.dart';
import '../entities/exchange_rate.dart';
import '../entities/financial_summary.dart';
import '../entities/journal_entry.dart';
import '../entities/journal_entry_line.dart';

abstract class AccountingRepository {
  // Catálogos
  Future<Result<List<Currency>>> getCurrencies();
  Future<Result<List<ExchangeRate>>> getLatestExchangeRates();
  Future<Result<void>> setExchangeRate({
    required String currencyCode,
    required double rateToBase,
    required DateTime effectiveDate,
  });
  Future<Result<List<Account>>> getAccounts();

  // Asientos
  Future<Result<List<JournalEntry>>> getJournalEntries({
    DateTime? from,
    DateTime? to,
    int limit,
  });
  Future<Result<String>> createJournalEntry({
    required DateTime entryDate,
    required String description,
    required String currencyCode,
    required double exchangeRate,
    required List<JournalEntryLine> lines,
    String? reference,
  });

  // Reportes
  Future<Result<List<AccountBalanceLine>>> getBalanceSheet(DateTime asOfDate);
  Future<Result<List<AccountBalanceLine>>> getIncomeStatement(
      DateTime startDate,
      DateTime endDate,
      );
  Future<Result<FinancialSummary>> getFinancialSummary(
      DateTime startDate,
      DateTime endDate,
      );

  // Cuentas por cobrar / pagar
  Future<Result<List<ReceivablePayable>>> getAccountsReceivable();
  Future<Result<List<ReceivablePayable>>> getAccountsPayable();
  Future<Result<void>> registerReceivablePayment({
    required String receivableId,
    required double amount,
  });
  Future<Result<void>> registerPayablePayment({
    required String payableId,
    required double amount,
  });
}