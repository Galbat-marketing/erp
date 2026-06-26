import '../../domain/entities/account.dart';
import '../../domain/entities/account_type.dart';

class AccountModel extends Account {
  const AccountModel({
    required super.id,
    required super.code,
    required super.name,
    required super.type,
    required super.isActive,
    super.parentId,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      type: AccountType.fromString(json['type'] as String),
      isActive: json['is_active'] as bool,
      parentId: json['parent_id'] as String?,
    );
  }
}