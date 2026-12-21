import 'package:json_annotation/json_annotation.dart';

part 'update_account_state_request_model.g.dart';

@JsonSerializable()
class UpdateAccountStateRequestModel {
  final bool isActive;

  const UpdateAccountStateRequestModel({
    required this.isActive,
  });

  factory UpdateAccountStateRequestModel.fromJson(Map<String, dynamic> json) => _$UpdateAccountStateRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateAccountStateRequestModelToJson(this);
}
