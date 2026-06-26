import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/accounting_remote_datasource.dart';
import '../../data/repositories/accounting_repository_impl.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/currency.dart';
import '../../domain/entities/exchange_rate.dart';
import '../../domain/entities/financial_summary.dart';
import '../../domain/entities/journal_entry.dart';
import '../../domain/entities/journal_entry_line.dart';
import '../../domain/repositories/accounting_repository.dart';
import '../../domain/usecases/create_journal_entry_usecase.dart';
import '../../domain/usecases/get_accounts_payable_usecase.dart';
import '../../domain/usecases/get_accounts_receivable_usecase.dart';
import '../../domain/usecases/get_accounts_usecase.dart';
import '../../domain/usecases/get_exchange_rates_usecase.dart';
import '../../domain/usecases/get_financial_summary_usecase.dart';
import '../../domain/usecases/get_journal_entries_usecase.dart';
import '../../domain/usecases/get_accounts_payable_usecase.dart';       // ← probablemente faltaba
import '../../domain/usecases/get_accounts_receivable_usecase.dart';

// --- Infraestructura ---

final Provider<AccountingRemoteDataSource> accountingRemoteDataSourceProvider =
Provider<AccountingRemoteDataSource>(
      (Ref ref) => AccountingRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final Provider<AccountingRepository> accountingRepositoryProvider =
Provider<AccountingRepository>(
      (Ref ref) =>
      AccountingRepositoryImpl(ref.watch(accountingRemoteDataSourceProvider)),
);

// --- Usecases ---

final Provider<GetAccountsUseCase> getAccountsUseCaseProvider =
Provider<GetAccountsUseCase>(
      (Ref ref) => GetAccountsUseCase(ref.watch(accountingRepositoryProvider)),
);

final Provider<CreateJournalEntryUseCase> createJournalEntryUseCaseProvider =
Provider<CreateJournalEntryUseCase>(
      (Ref ref) =>
      CreateJournalEntryUseCase(ref.watch(accountingRepositoryProvider)),
);

final Provider<GetJournalEntriesUseCase> getJournalEntriesUseCaseProvider =
Provider<GetJournalEntriesUseCase>(
      (Ref ref) =>
      GetJournalEntriesUseCase(ref.watch(accountingRepositoryProvider)),
);

final Provider<GetFinancialSummaryUseCase> getFinancialSummaryUseCaseProvider =
Provider<GetFinancialSummaryUseCase>(
      (Ref ref) =>
      GetFinancialSummaryUseCase(ref.watch(accountingRepositoryProvider)),
);

final Provider<GetAccountsReceivableUseCase>
getAccountsReceivableUseCaseProvider =
Provider<GetAccountsReceivableUseCase>(
      (Ref ref) =>
      GetAccountsReceivableUseCase(ref.watch(accountingRepositoryProvider)),
);

final Provider<GetAccountsPayableUseCase> getAccountsPayableUseCaseProvider =
Provider<GetAccountsPayableUseCase>(
      (Ref ref) =>
      GetAccountsPayableUseCase(ref.watch(accountingRepositoryProvider)),
);

final Provider<GetExchangeRatesUseCase> getExchangeRatesUseCaseProvider =
Provider<GetExchangeRatesUseCase>(
      (Ref ref) =>
      GetExchangeRatesUseCase(ref.watch(accountingRepositoryProvider)),
);

// --- Datos de catálogo (cacheados mientras la app vive) ---

final FutureProvider<List<Currency>> currenciesProvider =
FutureProvider<List<Currency>>((Ref ref) async {
  final Result<List<Currency>> result =
  await ref.watch(accountingRepositoryProvider).getCurrencies();
  return result.when(
    success: (List<Currency> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<Account>> accountsProvider =
FutureProvider<List<Account>>((Ref ref) async {
  final Result<List<Account>> result =
  await ref.watch(getAccountsUseCaseProvider).call();
  return result.when(
    success: (List<Account> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<ExchangeRate>> exchangeRatesProvider =
FutureProvider<List<ExchangeRate>>((Ref ref) async {
  final Result<List<ExchangeRate>> result =
  await ref.watch(getExchangeRatesUseCaseProvider).call();
  return result.when(
    success: (List<ExchangeRate> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

// --- Rango de fechas seleccionado para reportes/dashboard ---

class DateRange {
  const DateRange({required this.start, required this.end});
  final DateTime start;
  final DateTime end;
}

final selectedDateRangeProvider = NotifierProvider<DateRangeNotifier, DateRange>(
  DateRangeNotifier.new,
);

class DateRangeNotifier extends Notifier<DateRange> {
  @override
  DateRange build() {
    final DateTime now = DateTime.now();
    return DateRange(
      start: DateTime(now.year, now.month),
      end: DateTime(now.year, now.month + 1, 0),
    );
  }

  void setRange(DateRange range) => state = range;
}

final FutureProvider<FinancialSummary> financialSummaryProvider =
FutureProvider<FinancialSummary>((Ref ref) async {
  final DateRange range = ref.watch(selectedDateRangeProvider);
  final Result<FinancialSummary> result =
  await ref.watch(getFinancialSummaryUseCaseProvider).call(
    range.start,
    range.end,
  );
  return result.when(
    success: (FinancialSummary data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<JournalEntry>> journalEntriesProvider =
FutureProvider<List<JournalEntry>>((Ref ref) async {
  final DateRange range = ref.watch(selectedDateRangeProvider);
  final Result<List<JournalEntry>> result =
  await ref.watch(getJournalEntriesUseCaseProvider).call(
    from: range.start,
    to: range.end,
  );
  return result.when(
    success: (List<JournalEntry> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<ReceivablePayable>> accountsReceivableProvider =
FutureProvider<List<ReceivablePayable>>((Ref ref) async {
  final Result<List<ReceivablePayable>> result =
  await ref.watch(getAccountsReceivableUseCaseProvider).call();
  return result.when(
    success: (List<ReceivablePayable> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

final FutureProvider<List<ReceivablePayable>> accountsPayableProvider =
FutureProvider<List<ReceivablePayable>>((Ref ref) async {
  final Result<List<ReceivablePayable>> result =
  await ref.watch(getAccountsPayableUseCaseProvider).call();
  return result.when(
    success: (List<ReceivablePayable> data) => data,
    failure: (failure) => throw Exception(failure.message),
  );
});

// --- Controlador de creación de asientos (formulario) ---

sealed class JournalEntryFormState {
  const JournalEntryFormState();
}

class JournalEntryFormIdle extends JournalEntryFormState {
  const JournalEntryFormIdle();
}

class JournalEntryFormSubmitting extends JournalEntryFormState {
  const JournalEntryFormSubmitting();
}

class JournalEntryFormSuccess extends JournalEntryFormState {
  const JournalEntryFormSuccess(this.entryId);
  final String entryId;
}

class JournalEntryFormError extends JournalEntryFormState {
  const JournalEntryFormError(this.message);
  final String message;
}

final NotifierProvider<JournalEntryFormController, JournalEntryFormState>
journalEntryFormControllerProvider =
NotifierProvider<JournalEntryFormController, JournalEntryFormState>(
  JournalEntryFormController.new,
);

class JournalEntryFormController extends Notifier<JournalEntryFormState> {
  @override
  JournalEntryFormState build() => const JournalEntryFormIdle();

  Future<void> submit({
    required DateTime entryDate,
    required String description,
    required String currencyCode,
    required double exchangeRate,
    required List<JournalEntryLine> lines,
    String? reference,
  }) async {
    state = const JournalEntryFormSubmitting();

    final Result<String> result =
    await ref.read(createJournalEntryUseCaseProvider).call(
      entryDate: entryDate,
      description: description,
      currencyCode: currencyCode,
      exchangeRate: exchangeRate,
      lines: lines,
      reference: reference,
    );

    state = result.when(
      success: JournalEntryFormSuccess.new,
      failure: (failure) => JournalEntryFormError(failure.message),
    );

    if (result.isSuccess) {
      ref.invalidate(journalEntriesProvider);
      ref.invalidate(financialSummaryProvider);
    }
  }

  void reset() => state = const JournalEntryFormIdle();
}