// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fawry_cash_out_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FawryCashOutRequestModel _$FawryCashOutRequestModelFromJson(
  Map<String, dynamic> json,
) => FawryCashOutRequestModel(
  fawryMachineAccountId: json['fawryMachineAccountId'] as String,
  drawerAccountId: json['drawerAccountId'] as String,
  grossAmount: (json['grossAmount'] as num).toDouble(),
  commissionAmount: (json['commissionAmount'] as num).toDouble(),
  referenceTransactionNumber: json['referenceTransactionNumber'] as String?,
  customerName: json['customerName'] as String?,
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$FawryCashOutRequestModelToJson(
  FawryCashOutRequestModel instance,
) => <String, dynamic>{
  'fawryMachineAccountId': instance.fawryMachineAccountId,
  'drawerAccountId': instance.drawerAccountId,
  'grossAmount': instance.grossAmount,
  'commissionAmount': instance.commissionAmount,
  'referenceTransactionNumber': instance.referenceTransactionNumber,
  'customerName': instance.customerName,
  'notes': instance.notes,
};
