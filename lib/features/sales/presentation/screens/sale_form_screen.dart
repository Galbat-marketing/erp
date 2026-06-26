import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/product_ref.dart';
import '../../domain/entities/sale_item.dart';
import '../providers/sales_providers.dart';
import '../widgets/sale_item_row.dart';

class _DraftItem {
  _DraftItem();
  String? productId;
  final TextEditingController quantityController = TextEditingController(text: '1');
  final TextEditingController priceController = TextEditingController();

  void dispose() {
    quantityController.dispose();
    priceController.dispose();
  }
}

class SaleFormScreen extends ConsumerStatefulWidget {
  const SaleFormScreen({super.key});

  @override
  ConsumerState<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends ConsumerState<SaleFormScreen> {
  String? _customerId;
  PaymentMethod _paymentMethod = PaymentMethod.efectivo;
  bool _isPaid = true;
  DateTime _saleDate = DateTime.now();
  final List<_DraftItem> _items = <_DraftItem>[_DraftItem()];

  @override
  void dispose() {
    for (final _DraftItem item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _addItem() => setState(() => _items.add(_DraftItem()));

  void _removeItem(int index) {
    if (_items.length <= 1) return;
    setState(() {
      _items[index].dispose();
      _items.removeAt(index);
    });
  }

  double get _total => _items.fold<double>(0, (double sum, _DraftItem item) {
    final double qty = double.tryParse(item.quantityController.text.replaceAll(',', '.')) ?? 0;
    final double price = double.tryParse(item.priceController.text.replaceAll(',', '.')) ?? 0;
    return sum + (qty * price);
  });

  Future<void> _submit() async {
    if (_customerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un cliente.')),
      );
      return;
    }
    if (_items.any((_DraftItem i) => i.productId == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un producto en cada línea.')),
      );
      return;
    }

    final List<ProductRef> products = ref.read(productsProvider).value ?? <ProductRef>[];
    final String currencyCode =
        products.firstOrNull?.currencyCode ?? 'USD'; // simplificación: moneda del primer producto

    final List<SaleItem> saleItems = _items.map((_DraftItem item) {
      return SaleItem(
        productId: item.productId!,
        quantity: double.tryParse(item.quantityController.text.replaceAll(',', '.')) ?? 0,
        unitPrice: double.tryParse(item.priceController.text.replaceAll(',', '.')) ?? 0,
      );
    }).toList();

    await ref.read(saleFormControllerProvider.notifier).submit(
      customerId: _customerId!,
      saleDate: _saleDate,
      currencyCode: currencyCode,
      exchangeRate: 1.0,
      paymentMethod: _paymentMethod,
      isPaid: _isPaid,
      items: saleItems,
      dueDate: _isPaid ? null : _saleDate.add(const Duration(days: 30)),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SaleFormState>(saleFormControllerProvider,
            (SaleFormState? previous, SaleFormState next) {
          if (next is SaleFormSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Venta registrada correctamente.')),
            );
            context.pop();
          } else if (next is SaleFormError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next.message)));
          }
        });

    final AsyncValue<List<Customer>> customersAsync = ref.watch(customersProvider);
    final AsyncValue<List<ProductRef>> productsAsync = ref.watch(productsProvider);
    final SaleFormState formState = ref.watch(saleFormControllerProvider);
    final bool isSubmitting = formState is SaleFormSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva venta')),
      body: customersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object e, StackTrace s) => Center(child: Text('Error: $e')),
        data: (List<Customer> customers) => productsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object e, StackTrace s) => Center(child: Text('Error: $e')),
          data: (List<ProductRef> products) => ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              DropdownButtonFormField<String>(
                initialValue: _customerId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Cliente'),
                items: customers
                    .map((Customer c) =>
                    DropdownMenuItem<String>(value: c.id, child: Text(c.fullName)))
                    .toList(),
                onChanged: (String? v) => setState(() => _customerId = v),
              ),
              const SizedBox(height: AppSpacing.md),
              InkWell(
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: _saleDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _saleDate = picked);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Fecha de venta'),
                  child: Text('${_saleDate.day}/${_saleDate.month}/${_saleDate.year}'),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Productos', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              ..._items.asMap().entries.map((MapEntry<int, _DraftItem> entry) {
                final int index = entry.key;
                final _DraftItem item = entry.value;
                return SaleItemRow(
                  products: products,
                  selectedProductId: item.productId,
                  quantityController: item.quantityController,
                  priceController: item.priceController,
                  onProductChanged: (String? v) {
                    setState(() {
                      item.productId = v;
                      final ProductRef? product =
                      products.firstWhereOrNull((ProductRef p) => p.id == v);
                      if (product != null) {
                        item.priceController.text = product.unitPrice.toStringAsFixed(2);
                      }
                    });
                  },
                  onRemove: () => _removeItem(index),
                );
              }),
              OutlinedButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Agregar producto'),
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<PaymentMethod>(
                initialValue: _paymentMethod,
                decoration: const InputDecoration(labelText: 'Método de pago (registro manual)'),
                items: PaymentMethod.values
                    .map((PaymentMethod m) =>
                    DropdownMenuItem<PaymentMethod>(value: m, child: Text(m.displayName)))
                    .toList(),
                onChanged: (PaymentMethod? v) =>
                    setState(() => _paymentMethod = v ?? _paymentMethod),
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile(
                title: const Text('¿Venta pagada de inmediato?'),
                subtitle: Text(_isPaid
                    ? 'Se registrará como pagada.'
                    : 'Se creará una cuenta por cobrar (crédito a 30 días).'),
                value: _isPaid,
                onChanged: (bool v) => setState(() => _isPaid = v),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text('Total', style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        _total.toStringAsFixed(2),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Registrar venta',
                isLoading: isSubmitting,
                onPressed: isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}