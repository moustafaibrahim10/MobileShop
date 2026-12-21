// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manager_register_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManagerRegisterRequestModel _$ManagerRegisterRequestModelFromJson(
  Map<String, dynamic> json,
) => ManagerRegisterRequestModel(
  fullName: json['fullName'] as String,
  username: json['username'] as String,
  password: json['password'] as String,
  shopName: json['shopName'] as String,
  role: json['role'] as String? ?? 'ShopAdmin',
);

Map<String, dynamic> _$ManagerRegisterRequestModelToJson(
  ManagerRegisterRequestModel instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'username': instance.username,
  'password': instance.password,
  'shopName': instance.shopName,
  'role': instance.role,
};
