import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exceptions.dart';
import '../models/category_model.dart';
import '../models/inventory_audit_model.dart';
import '../models/inventory_product_model.dart';
import '../models/stock_movement_model.dart';
import '../models/supplier_model.dart';

class InventoryRemoteDataSource {
  InventoryRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<CategoryModel>> getCategories() async {
    try {
      final List<dynamic> data = await _client
          .from('categories')
          .select()
          .eq('is_active', true)
          .order('name');

      return data
          .map((dynamic e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar las categorías: ${e.message}');
    }
  }

  Future<List<SupplierModel>> getSuppliers() async {
    try {
      final List<dynamic> data = await _client
          .from('suppliers')
          .select()
          .eq('is_active', true)
          .order('name');

      return data
          .map((dynamic e) => SupplierModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar los proveedores: ${e.message}');
    }
  }

  Future<List<InventoryProductModel>> getProducts() async {
    try {
      final List<dynamic> data = await _client
          .from('products')
          .select('*, categories(name), suppliers(name)')
          .eq('is_active', true)
          .order('name');

      return data
          .map((dynamic e) =>
          InventoryProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudieron cargar los productos: ${e.message}');
    }
  }

  Future<String> createProduct(Map<String, dynamic> insertJson) async {
    try {
      final Map<String, dynamic> data = await _client
          .from('products')
          .insert(insertJson)
          .select('id')
          .single();
      return data['id'] as String;
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo crear el producto: ${e.message}');
    }
  }

  Future<List<InventoryProductModel>> getLowStockProducts() async {
    try {
      final List<dynamic> data = await _client.rpc<List<dynamic>>(
        'get_low_stock_products',
      );
      // La RPC devuelve columnas planas (sin join embebido); se mapea
      // manualmente a un InventoryProductModel parcial pero suficiente
      // para mostrar la alerta de bajo stock.
      return data.map((dynamic e) {
        final Map<String, dynamic> row = e as Map<String, dynamic>;
        return InventoryProductModel(
          id: row['product_id'] as String,
          sku: row['sku'] as String,
          name: row['name'] as String,
          unitPrice: 0,
          costPrice: 0,
          currencyCode: '',
          currentStock: (row['current_stock'] as num).toDouble(),
          reorderPoint: (row['reorder_point'] as num).toDouble(),
          unitOfMeasure: row['unit_of_measure'] as String,
          isActive: true,
          categoryName: row['category_name'] as String?,
        );
      }).toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo cargar el inventario bajo: ${e.message}');
    }
  }

  Future<String> registerStockMovement({
    required String productId,
    required String movementType,
    required double quantity,
    double? unitCost,
    String? reference,
    String? notes,
  }) async {
    try {
      final dynamic movementId = await _client.rpc<dynamic>(
        'register_stock_movement',
        params: <String, dynamic>{
          'p_product_id': productId,
          'p_movement_type': movementType,
          'p_quantity': quantity,
          'p_unit_cost': unitCost,
          'p_reference': reference,
          'p_notes': notes,
        },
      );
      return movementId as String;
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo registrar el movimiento: ${e.message}');
    }
  }

  Future<List<StockMovementModel>> getMovementHistory({
    String? productId,
    int limit = 100,
  }) async {
    try {
      var query = _client
          .from('stock_movements')
          .select('*, products(name), profiles(full_name)');

      if (productId != null) {
        query = query.eq('product_id', productId);
      }

      final List<dynamic> data =
      await query.order('created_at', ascending: false).limit(limit);

      return data
          .map((dynamic e) =>
          StockMovementModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo cargar el historial de movimientos: ${e.message}');
    }
  }

  Future<List<InventoryAuditEntryModel>> getAuditLog({String? productId}) async {
    try {
      var query = _client
          .from('inventory_audit_log')
          .select('*, products(name), profiles(full_name)');

      if (productId != null) {
        query = query.eq('product_id', productId);
      }

      final List<dynamic> data =
      await query.order('created_at', ascending: false).limit(200);

      return data
          .map((dynamic e) =>
          InventoryAuditEntryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo cargar la auditoría: ${e.message}');
    }
  }

  Future<String> createCategory({
    required String name,
    String? description,
  }) async {
    try {
      final dynamic id = await _client.rpc<dynamic>(
        'create_category',
        params: <String, dynamic>{'p_name': name, 'p_description': description},
      );
      return id as String;
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo crear la categoría: ${e.message}');
    }
  }

  Future<String> createSupplier({
    required String name,
    String? contactName,
    String? email,
    String? phone,
    String? address,
    String? taxId,
  }) async {
    try {
      final dynamic id = await _client.rpc<dynamic>(
        'create_supplier',
        params: <String, dynamic>{
          'p_name': name,
          'p_contact_name': contactName,
          'p_email': email,
          'p_phone': phone,
          'p_address': address,
          'p_tax_id': taxId,
        },
      );
      return id as String;
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo crear el proveedor: ${e.message}');
    }
  }

  Future<void> updateProduct({
    required String id,
    required String sku,
    required String name,
    required double unitPrice,
    required double costPrice,
    required String currencyCode,
    required String unitOfMeasure,
    required double reorderPoint,
    String? categoryId,
    String? supplierId,
  }) async {
    try {
      await _client.rpc<void>('update_product', params: <String, dynamic>{
        'p_id': id,
        'p_sku': sku,
        'p_name': name,
        'p_unit_price': unitPrice,
        'p_cost_price': costPrice,
        'p_currency_code': currencyCode,
        'p_unit_of_measure': unitOfMeasure,
        'p_reorder_point': reorderPoint,
        'p_category_id': categoryId,
        'p_supplier_id': supplierId,
      });
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo actualizar el producto: ${e.message}');
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _client.rpc<void>(
        'delete_product',
        params: <String, dynamic>{'p_id': id},
      );
    } on PostgrestException catch (e) {
      throw ServerException('No se pudo eliminar el producto: ${e.message}');
    }
  }
}