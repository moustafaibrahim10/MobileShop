// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_user_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateUserRequestModel _$CreateUserRequestModelFromJson(
  Map<String, dynamic> json,
) => CreateUserRequestModel(
  username: json['username'] as String,
  password: json['password'] as String,
  fullName: json['fullName'] as String,
  role: json['role'] as String,
);

Map<String, dynamic> _$CreateUserRequestModelToJson(
  CreateUserRequestModel instance,
) => <String, dynamic>{
  'username': instance.username,
  'password': instance.password,
  'fullName': instance.fullName,
  'role': instance.role,
};
