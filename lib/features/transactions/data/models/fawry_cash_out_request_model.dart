import 'package:json_annotation/json_annotation.dart';

part 'fawry_cash_out_request_model.g.dart';

@JsonSerializable()
class FawryCashOutRequestModel {
  final String fawryMachineAccountId;
  final String drawerAccountId;
  final double grossAmount;
  final double commissionAmount;
  final String? referenceTransactionNumber;
  final String? customerName;
  final String? notes;

  const FawryCashOutRequestModel({
    required this.fawryMachineAccountId,
    required this.drawerAccountId,
    required this.grossAmount,
    required this.commissionAmount,
    this.referenceTransactionNumber,
    this.customerName,
    this.notes,
  });

  factory FawryCashOutRequestModel.fromJson(Map<String, dynamic> json) =>
      _$FawryCashOutRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$FawryCashOutRequestModelToJson(this);
}
