import 'package:json_annotation/json_annotation.dart';

part 'cancel_transaction_request_model.g.dart';

@JsonSerializable()
class CancelTransactionRequestModel {
  final String reason;

  const CancelTransactionRequestModel({
    required this.reason,
  });

  factory CancelTransactionRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CancelTransactionRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CancelTransactionRequestModelToJson(this);
}
