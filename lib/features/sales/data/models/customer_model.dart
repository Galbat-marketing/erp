import '../../domain/entities/customer.dart';
import '../../domain/entities/customer_status.dart';

class CustomerModel extends Customer {
  const CustomerModel({
    required super.id,
    required super.fullName,
    required super.status,
    required super.createdAt,
    super.email,
    super.phone,
    super.taxId,
    super.address,
    super.notes,
    super.assignedTo,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] as String,
      fullName: json['full_name'] as String,
      status: CustomerStatus.fromString(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      taxId: json['tax_id'] as String?,
      address: json['address'] as String?,
      notes: json['notes'] as String?,
      assignedTo: json['assigned_to'] as String?,
    );
  }

  Map<String, dynamic> toInsertJson({required String createdBy}) {
    return <String, dynamic>{
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'tax_id': taxId,
      'address': address,
      'notes': notes,
      'status': status.value,
      'assigned_to': assignedTo,
      'created_by': createdBy,
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return <String, dynamic>{
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'tax_id': taxId,
      'address': address,
      'notes': notes,
      'status': status.value,
      'assigned_to': assignedTo,
    };
  }
}