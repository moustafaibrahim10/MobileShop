// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recharge_asset_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RechargeAssetRequestModel _$RechargeAssetRequestModelFromJson(
  Map<String, dynamic> json,
) => RechargeAssetRequestModel(
  shopAssetAccountId: json['shopAssetAccountId'] as String,
  amount: (json['amount'] as num).toDouble(),
  paidFromDrawer: json['paidFromDrawer'] as bool,
  drawerAccountId: json['drawerAccountId'] as String?,
  referenceNumber: json['referenceNumber'] as String?,
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$RechargeAssetRequestModelToJson(
  RechargeAssetRequestModel instance,
) => <String, dynamic>{
  'shopAssetAccountId': instance.shopAssetAccountId,
  'amount': instance.amount,
  'paidFromDrawer': instance.paidFromDrawer,
  if (instance.drawerAccountId case final value?) 'drawerAccountId': value,
  if (instance.referenceNumber case final value?) 'referenceNumber': value,
  if (instance.notes case final value?) 'notes': value,
};
