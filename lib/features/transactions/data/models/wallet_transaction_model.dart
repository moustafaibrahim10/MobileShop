import 'package:json_annotation/json_annotation.dart';

part 'wallet_transaction_model.g.dart';

@JsonSerializable()
class WalletTransactionModel {
  final String id;
  final String? transactionId;
  final String? accountName;
  final String? customerPhoneNumber;
  final String? customerName;
  final String? transactionType;
  final double? amount;
  final String? createdAt;
  final String? notes;

  const WalletTransactionModel({
    required this.id,
    this.transactionId,
    this.accountName,
    this.customerPhoneNumber,
    this.customerName,
    this.transactionType,
    this.amount,
    this.createdAt,
    this.notes,
  });

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) =>
      _$WalletTransactionModelFromJson(json);

  Map<String, dynamic> toJson() => _$WalletTransactionModelToJson(this);
}
