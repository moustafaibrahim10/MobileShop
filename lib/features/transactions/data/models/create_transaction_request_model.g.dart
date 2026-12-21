// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_transaction_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateTransactionRequestModel _$CreateTransactionRequestModelFromJson(
  Map<String, dynamic> json,
) => CreateTransactionRequestModel(
  type: json['type'] as String,
  drawerAccountId: json['drawerAccountId'] as String?,
  shopAssetAccountId: json['shopAssetAccountId'] as String?,
  grossAmount: (json['grossAmount'] as num).toDouble(),
  commissionAmount: (json['commissionAmount'] as num?)?.toDouble(),
  netAmount: (json['netAmount'] as num?)?.toDouble(),
  customerPhoneNumber: json['customerPhoneNumber'] as String?,
  customerName: json['customerName'] as String?,
  referenceTransactionNumber: json['referenceTransactionNumber'] as String?,
  expenseCategory: (json['expenseCategory'] as num?)?.toInt(),
  employeeName: json['employeeName'] as String?,
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$CreateTransactionRequestModelToJson(
  CreateTransactionRequestModel instance,
) => <String, dynamic>{
  'type': instance.type,
  if (instance.drawerAccountId case final value?) 'drawerAccountId': value,
  if (instance.shopAssetAccountId case final value?)
    'shopAssetAccountId': value,
  'grossAmount': instance.grossAmount,
  if (instance.commissionAmount case final value?) 'commissionAmount': value,
  if (instance.netAmount case final value?) 'netAmount': value,
  if (instance.customerPhoneNumber case final value?)
    'customerPhoneNumber': value,
  if (instance.customerName case final value?) 'customerName': value,
  if (instance.referenceTransactionNumber case final value?)
    'referenceTransactionNumber': value,
  if (instance.expenseCategory case final value?) 'expenseCategory': value,
  if (instance.employeeName case final value?) 'employeeName': value,
  if (instance.notes case final value?) 'notes': value,
};
