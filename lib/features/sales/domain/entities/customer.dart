import 'package:equatable/equatable.dart';

import 'customer_status.dart';

class Customer extends Equatable {
  const Customer({
    required this.id,
    required this.fullName,
    required this.status,
    required this.createdAt,
    this.email,
    this.phone,
    this.taxId,
    this.address,
    this.notes,
    this.assignedTo,
  });

  final String id;
  final String fullName;
  final CustomerStatus status;
  final DateTime createdAt;
  final String? email;
  final String? phone;
  final String? taxId;
  final String? address;
  final String? notes;
  final String? assignedTo;

  @override
  List<Object?> get props => <Object?>[
    id,
    fullName,
    status,
    createdAt,
    email,
    phone,
    taxId,
    address,
    notes,
    assignedTo,
  ];
}