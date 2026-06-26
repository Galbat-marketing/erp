import 'package:equatable/equatable.dart';

import 'account_type.dart';

class Account extends Equatable {
  const Account({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.isActive,
    this.parentId,
  });

  final String id;
  final String code;
  final String name;
  final AccountType type;
  final bool isActive;
  final String? parentId;

  String get displayLabel => '$code · $name';

  @override
  List<Object?> get props =>
      <Object?>[id, code, name, type, isActive, parentId];
}