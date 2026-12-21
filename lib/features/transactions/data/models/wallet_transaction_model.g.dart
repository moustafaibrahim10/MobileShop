// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_transaction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletTransactionModel _$WalletTransactionModelFromJson(
  Map<String, dynamic> json,
) => WalletTransactionModel(
  id: json['id'] as String,
  transactionId: json['transactionId'] as String?,
  accountName: json['accountName'] as String?,
  customerPhoneNumber: json['customerPhoneNumber'] as String?,
  customerName: json['customerName'] as String?,
  transactionType: json['transactionType'] as String?,
  amount: (json['amount'] as num?)?.toDouble(),
  createdAt: json['createdAt'] as String?,
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$WalletTransactionModelToJson(
  WalletTransactionModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'transactionId': instance.transactionId,
  'accountName': instance.accountName,
  'customerPhoneNumber': instance.customerPhoneNumber,
  'customerName': instance.customerName,
  'transactionType': instance.transactionType,
  'amount': instance.amount,
  'createdAt': instance.createdAt,
  'notes': instance.notes,
};
