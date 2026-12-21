// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_closing_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DailyClosingRequestModel _$DailyClosingRequestModelFromJson(
  Map<String, dynamic> json,
) => DailyClosingRequestModel(
  date: json['date'] as String,
  actualCashBalance: (json['actualCashBalance'] as num).toDouble(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$DailyClosingRequestModelToJson(
  DailyClosingRequestModel instance,
) => <String, dynamic>{
  'date': instance.date,
  'actualCashBalance': instance.actualCashBalance,
  'notes': instance.notes,
};
