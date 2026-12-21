import 'package:equatable/equatable.dart';
import '../../data/models/financial_summary_report_model.dart';

abstract class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object?> get props => [];
}

class ReportsInitial extends ReportsState {}

class ReportsLoading extends ReportsState {}

class ReportsLoaded extends ReportsState {
  final FinancialSummaryReportModel summaryReport;

  const ReportsLoaded({required this.summaryReport});

  @override
  List<Object?> get props => [summaryReport];
}

class ReportsError extends ReportsState {
  final String message;

  const ReportsError(this.message);

  @override
  List<Object?> get props => [message];
}
