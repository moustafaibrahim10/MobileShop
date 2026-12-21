// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_account_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateAccountRequestModel _$CreateAccountRequestModelFromJson(
  Map<String, dynamic> json,
) => CreateAccountRequestModel(
  name: json['name'] as String,
  type: json['type'] as String,
  provider: json['provider'] as String,
  openingBalance: (json['openingBalance'] as num).toDouble(),
);

Map<String, dynamic> _$CreateAccountRequestModelToJson(
  CreateAccountRequestModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'type': instance.type,
  'provider': instance.provider,
  'openingBalance': instance.openingBalance,
};
