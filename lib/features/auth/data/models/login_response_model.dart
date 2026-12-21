import 'package:json_annotation/json_annotation.dart';

part 'login_response_model.g.dart';

@JsonSerializable()
class LoginResponseModel {
  final String? token;
  final String? accessToken;
  final String? userId;
  final String? username;
  final String? role;
  final String? status;
  final String? shopId;
  final String? shopName;

  const LoginResponseModel({
    this.token,
    this.accessToken,
    this.userId,
    this.username,
    this.role,
    this.status,
    this.shopId,
    this.shopName,
  });

  String get effectiveAccessToken => accessToken ?? token ?? '';

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseModelToJson(this);
}
