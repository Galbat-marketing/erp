import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exceptions.dart';
import '../models/customer_model.dart';
import '../models/product_model.dart';
import '../models/sale_model.dart';
import '../models/sales_report_models.dart';

class SalesRemoteDataSource {
  SalesRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<CustomerModel>> getCustomers() async {
    try {
      final List<dynamic> data = await _client
          .from('customers')
          .select()
          .order('created_at', ascending: false);

      return data
          .map((dynamic e) => CustomerModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar los clientes: ${e.message}');
    }
  }

  Future<String> createCustomer(Map<String, dynamic> insertJson) async {
    try {
      final Map<String, dynamic> data = await _client
          .from('customers')
          .insert(insertJson)
          .select('id')
          .single();
      return data['id'] as String;
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo crear el cliente: ${e.message}');
    }
  }

  Future<void> updateCustomer(String id, Map<String, dynamic> updateJson) async {
    try {
      await _client.from('customers').update(updateJson).eq('id', id);
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo actualizar el cliente: ${e.message}');
    }
  }

  Future<List<ProductRefModel>> getProducts() async {
    try {
      final List<dynamic> data = await _client
          .from('products')
          .select()
          .eq('is_active', true)
          .order('name');

      return data
          .map((dynamic e) => ProductRefModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar los productos: ${e.message}');
    }
  }

  Future<List<SaleModel>> getSales({
    DateTime? from,
    DateTime? to,
    int limit = 100,
  }) async {
    try {
      var query = _client
          .from('sales')
          .select(
        '*, '
            'customers!sales_customer_id_fkey(full_name), '
            'profiles!sales_seller_id_fkey(full_name), '
            'sale_items(*, products(*))',
      )
          .neq('status', 'anulada');

      if (from != null) {
        query = query.gte('sale_date', from.toIso8601String().split('T').first);
      }
      if (to != null) {
        query = query.lte('sale_date', to.toIso8601String().split('T').first);
      }

      final List<dynamic> data =
      await query.order('sale_date', ascending: false).limit(limit);

      return data
          .map((dynamic e) => SaleModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar las ventas: ${e.message}');
    }
  }

  Future<SaleModel> getSaleById(String id) async {
    try {
      final Map<String, dynamic> data = await _client
          .from('sales')
          .select(
        '*, '
            'customers!sales_customer_id_fkey(full_name), '
            'profiles!sales_seller_id_fkey(full_name), '
            'sale_items(*, products(*))',
      )
          .eq('id', id)
          .single();
      return SaleModel.fromJson(data);
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo cargar la venta: ${e.message}');
    }
  }



  Future<String> createSale({
    required String customerId,
    required DateTime saleDate,
    required String currencyCode,
    required double exchangeRate,
    required String paymentMethod,
    required bool isPaid,
    required DateTime? dueDate,
    required String? notes,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final dynamic saleId = await _client.rpc<dynamic>(
        'create_sale',
        params: <String, dynamic>{
          'p_customer_id': customerId,
          'p_sale_date': saleDate.toIso8601String().split('T').first,
          'p_currency_code': currencyCode,
          'p_exchange_rate': exchangeRate,
          'p_payment_method': paymentMethod,
          'p_is_paid': isPaid,
          'p_due_date': dueDate?.toIso8601String().split('T').first,
          'p_notes': notes,
          'p_items': items,
        },
      );
      return saleId as String;
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo registrar la venta: ${e.message}');
    }
  }

  Future<void> voidSale(String saleId) async {
    try {
      await _client.rpc<void>(
        'void_sale',
        params: <String, dynamic>{'p_sale_id': saleId},
      );
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo anular la venta: ${e.message}');
    }
  }

  Future<List<SalesBySellerModel>> getSalesBySeller(
      DateTime start,
      DateTime end,
      ) async {
    try {
      final List<dynamic> data = await _client.rpc<List<dynamic>>(
        'get_sales_by_seller',
        params: <String, dynamic>{
          'start_date': start.toIso8601String().split('T').first,
          'end_date': end.toIso8601String().split('T').first,
        },
      );
      return data
          .map((dynamic e) =>
          SalesBySellerModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo generar el reporte por vendedor: ${e.message}');
    }
  }

  Future<List<SalesByProductModel>> getSalesByProduct(
      DateTime start,
      DateTime end,
      ) async {
    try {
      final List<dynamic> data = await _client.rpc<List<dynamic>>(
        'get_sales_by_product',
        params: <String, dynamic>{
          'start_date': start.toIso8601String().split('T').first,
          'end_date': end.toIso8601String().split('T').first,
        },
      );
      return data
          .map((dynamic e) =>
          SalesByProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo generar el reporte por producto: ${e.message}');
    }
  }

  Future<List<SalesTimeseriesPointModel>> getSalesTimeseries(
      DateTime start,
      DateTime end,
      ) async {
    try {
      final List<dynamic> data = await _client.rpc<List<dynamic>>(
        'get_sales_timeseries',
        params: <String, dynamic>{
          'start_date': start.toIso8601String().split('T').first,
          'end_date': end.toIso8601String().split('T').first,
        },
      );
      return data
          .map((dynamic e) =>
          SalesTimeseriesPointModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo generar la tendencia de ventas: ${e.message}');
    }
  }

  Future<void> markAsPaid(String saleId) async {
    try {
      await _client.rpc<void>(
        'mark_sale_as_paid',
        params: <String, dynamic>{'p_sale_id': saleId},
      );
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo marcar como pagada: ${e.message}');
    }
  }
}