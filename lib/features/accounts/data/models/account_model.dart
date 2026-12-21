import '../../domain/entities/account.dart';
class AccountModel extends Account {
  const AccountModel({
    required super.id,
    required super.shopId,
    required super.name,
    required super.type,
    required super.provider,
    required super.currentBalance,
    required super.openingBalance,
    required super.isActive,
    required super.createdAtUtc,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['id']?.toString() ?? '',
      shopId: json['shopId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      provider: json['provider']?.toString() ?? '',
      currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0.0,
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      isActive: json['isActive'] == true,
      createdAtUtc: json['createdAtUtc']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopId': shopId,
      'name': name,
      'type': type,
      'provider': provider,
      'currentBalance': currentBalance,
      'openingBalance': openingBalance,
      'isActive': isActive,
      'createdAtUtc': createdAtUtc,
    };
  }
}

