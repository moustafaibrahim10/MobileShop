import 'package:json_annotation/json_annotation.dart';

part 'user_profile_model.g.dart';

@JsonSerializable()
class UserProfileModel {
  final String? userId;
  final String? username;
  final String? role;
  final String? status;
  final String? shopId;
  final String? shopName;
  final String? email;

  const UserProfileModel({
    this.userId,
    this.username,
    this.role,
    this.status,
    this.shopId,
    this.shopName,
    this.email,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      _$UserProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileModelToJson(this);
}
