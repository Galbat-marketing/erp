import 'package:equatable/equatable.dart';

class Supplier extends Equatable {
  const Supplier({
    required this.id,
    required this.name,
    required this.isActive,
    this.contactName,
    this.email,
    this.phone,
    this.address,
    this.taxId,
  });

  final String id;
  final String name;
  final bool isActive;
  final String? contactName;
  final String? email;
  final String? phone;
  final String? address;
  final String? taxId;

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    isActive,
    contactName,
    email,
    phone,
    address,
    taxId,
  ];
}