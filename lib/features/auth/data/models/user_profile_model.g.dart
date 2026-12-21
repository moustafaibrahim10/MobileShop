// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProfileModel _$UserProfileModelFromJson(Map<String, dynamic> json) =>
    UserProfileModel(
      userId: json['userId'] as String?,
      username: json['username'] as String?,
      role: json['role'] as String?,
      status: json['status'] as String?,
      shopId: json['shopId'] as String?,
      shopName: json['shopName'] as String?,
      email: json['email'] as String?,
    );

Map<String, dynamic> _$UserProfileModelToJson(UserProfileModel instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'username': instance.username,
      'role': instance.role,
      'status': instance.status,
      'shopId': instance.shopId,
      'shopName': instance.shopName,
      'email': instance.email,
    };
