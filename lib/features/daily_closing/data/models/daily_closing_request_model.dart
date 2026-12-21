import 'package:json_annotation/json_annotation.dart';

part 'daily_closing_request_model.g.dart';

@JsonSerializable()
class DailyClosingRequestModel {
  final String date;
  final double actualCashBalance;
  final String? notes;

  const DailyClosingRequestModel({
    required this.date,
    required this.actualCashBalance,
    this.notes,
  });

  factory DailyClosingRequestModel.fromJson(Map<String, dynamic> json) =>
      _$DailyClosingRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$DailyClosingRequestModelToJson(this);
}
