// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginResponseModel _$LoginResponseModelFromJson(Map<String, dynamic> json) =>
    LoginResponseModel(
      token: json['token'] as String?,
      accessToken: json['accessToken'] as String?,
      userId: json['userId'] as String?,
      username: json['username'] as String?,
      role: json['role'] as String?,
      status: json['status'] as String?,
      shopId: json['shopId'] as String?,
      shopName: json['shopName'] as String?,
    );

Map<String, dynamic> _$LoginResponseModelToJson(LoginResponseModel instance) =>
    <String, dynamic>{
      'token': instance.token,
      'accessToken': instance.accessToken,
      'userId': instance.userId,
      'username': instance.username,
      'role': instance.role,
      'status': instance.status,
      'shopId': instance.shopId,
      'shopName': instance.shopName,
    };
