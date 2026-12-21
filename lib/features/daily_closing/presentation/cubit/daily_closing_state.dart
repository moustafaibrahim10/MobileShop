import 'package:equatable/equatable.dart';
import '../../data/models/daily_closing_preview_model.dart';
import '../../data/models/daily_closing_record_model.dart';

abstract class DailyClosingState extends Equatable {
  const DailyClosingState();

  @override
  List<Object?> get props => [];
}

class DailyClosingInitial extends DailyClosingState {}

class DailyClosingLoading extends DailyClosingState {}

class DailyClosingLoaded extends DailyClosingState {
  final DailyClosingPreviewModel preview;
  final List<DailyClosingRecordModel> history;

  const DailyClosingLoaded({
    required this.preview,
    required this.history,
  });

  @override
  List<Object?> get props => [preview, history];
}

class DailyClosingError extends DailyClosingState {
  final String message;

  const DailyClosingError(this.message);

  @override
  List<Object?> get props => [message];
}

class DailyClosingSubmittedSuccess extends DailyClosingState {
  final List<DailyClosingRecordModel> records;

  const DailyClosingSubmittedSuccess(this.records);

  @override
  List<Object?> get props => [records];
}
