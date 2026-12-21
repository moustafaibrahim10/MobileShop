import 'package:json_annotation/json_annotation.dart';

part 'create_transaction_request_model.g.dart';

@JsonSerializable(includeIfNull: false)
class CreateTransactionRequestModel {
  final String type;
  final String? drawerAccountId;
  final String? shopAssetAccountId;
  final double grossAmount;
  final double? commissionAmount;
  final double? netAmount;
  final String? customerPhoneNumber;
  final String? customerName;
  final String? referenceTransactionNumber;
  final int? expenseCategory;
  final String? employeeName;
  final String? notes;

  const CreateTransactionRequestModel({
    required this.type,
    this.drawerAccountId,
    this.shopAssetAccountId,
    required this.grossAmount,
    this.commissionAmount,
    this.netAmount,
    this.customerPhoneNumber,
    this.customerName,
    this.referenceTransactionNumber,
    this.expenseCategory,
    this.employeeName,
    this.notes,
  });

  factory CreateTransactionRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateTransactionRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateTransactionRequestModelToJson(this);
}
