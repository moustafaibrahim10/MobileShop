import 'package:json_annotation/json_annotation.dart';

part 'create_user_request_model.g.dart';

@JsonSerializable()
class CreateUserRequestModel {
  final String username;
  final String password;
  final String fullName;
  final String role;

  const CreateUserRequestModel({
    required this.username,
    required this.password,
    required this.fullName,
    required this.role,
  });

  factory CreateUserRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateUserRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateUserRequestModelToJson(this);
}
