import 'package:json_annotation/json_annotation.dart';

part 'drawer_income_request_model.g.dart';

@JsonSerializable()
class DrawerIncomeRequestModel {
  final String? drawerAccountId;
  final double amount;
  final String? notes;

  const DrawerIncomeRequestModel({
    this.drawerAccountId,
    required this.amount,
    this.notes,
  });

  factory DrawerIncomeRequestModel.fromJson(Map<String, dynamic> json) =>
      _$DrawerIncomeRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$DrawerIncomeRequestModelToJson(this);
}
