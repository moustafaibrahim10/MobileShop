import 'package:json_annotation/json_annotation.dart';

part 'recharge_asset_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class RechargeAssetRequestModel {
  final String shopAssetAccountId;
  final double amount;
  final bool paidFromDrawer;
  final String? drawerAccountId;
  final String? referenceNumber;
  final String? notes;

  const RechargeAssetRequestModel({
    required this.shopAssetAccountId,
    required this.amount,
    required this.paidFromDrawer,
    this.drawerAccountId,
    this.referenceNumber,
    this.notes,
  });

  factory RechargeAssetRequestModel.fromJson(Map<String, dynamic> json) =>
      _$RechargeAssetRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$RechargeAssetRequestModelToJson(this);
}
