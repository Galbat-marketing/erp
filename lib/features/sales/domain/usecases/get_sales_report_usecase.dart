import '../../../../core/utils/result.dart';
import '../entities/sales_report.dart';
import '../repositories/sales_repository.dart';

/// Agrupa las tres consultas de reporte para que la UI las pida con una
/// sola llamada lógica si lo necesita.
class GetSalesReportUseCase {
  const GetSalesReportUseCase(this._repository);

  final SalesRepository _repository;

  Future<Result<List<SalesBySeller>>> bySeller(DateTime start, DateTime end) {
    return _repository.getSalesBySeller(start, end);
  }

  Future<Result<List<SalesByProduct>>> byProduct(DateTime start, DateTime end) {
    return _repository.getSalesByProduct(start, end);
  }

  Future<Result<List<SalesTimeseriesPoint>>> timeseries(DateTime start, DateTime end) {
    return _repository.getSalesTimeseries(start, end);
  }
}