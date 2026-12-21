import 'package:json_annotation/json_annotation.dart';

part 'manager_register_request_model.g.dart';

@JsonSerializable()
class ManagerRegisterRequestModel {
  final String fullName;
  final String username;
  final String password;
  final String shopName;
  final String role;

  const ManagerRegisterRequestModel({
    required this.fullName,
    required this.username,
    required this.password,
    required this.shopName,
    this.role = 'ShopAdmin',
  });

  factory ManagerRegisterRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ManagerRegisterRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$ManagerRegisterRequestModelToJson(this);
}
