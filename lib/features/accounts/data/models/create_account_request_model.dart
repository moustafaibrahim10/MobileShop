import 'package:json_annotation/json_annotation.dart';

part 'create_account_request_model.g.dart';

@JsonSerializable()
class CreateAccountRequestModel {
  final String name;
  final String type;
  final String provider;
  final double openingBalance;

  const CreateAccountRequestModel({
    required this.name,
    required this.type,
    required this.provider,
    required this.openingBalance,
  });

  factory CreateAccountRequestModel.fromJson(Map<String, dynamic> json) => _$CreateAccountRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateAccountRequestModelToJson(this);
}
