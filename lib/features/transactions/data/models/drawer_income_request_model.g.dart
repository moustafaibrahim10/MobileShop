// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drawer_income_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DrawerIncomeRequestModel _$DrawerIncomeRequestModelFromJson(
  Map<String, dynamic> json,
) => DrawerIncomeRequestModel(
  drawerAccountId: json['drawerAccountId'] as String?,
  amount: (json['amount'] as num).toDouble(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$DrawerIncomeRequestModelToJson(
  DrawerIncomeRequestModel instance,
) => <String, dynamic>{
  'drawerAccountId': instance.drawerAccountId,
  'amount': instance.amount,
  'notes': instance.notes,
};
