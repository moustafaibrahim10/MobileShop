import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/usecases/get_financial_summary_report.dart';
import 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  final GetFinancialSummaryReport getFinancialSummaryReport;
  String _startDate = _firstDayOfCurrentMonth();
  String _endDate = _formatDate(DateTime.now());

  ReportsCubit({required this.getFinancialSummaryReport})
    : super(ReportsInitial());

  String get startDate => _startDate;
  String get endDate => _endDate;

  Future<void> loadReports({
    String? startDate,
    String? endDate,
    bool isSilent = false,
  }) async {
    if (startDate != null) _startDate = startDate;
    if (endDate != null) _endDate = endDate;

    if (!isSilent) {
      emit(ReportsLoading());
    }
    try {
      final summary = await getFinancialSummaryReport(
        startDate: _startDate,
        endDate: _endDate,
      );
      emit(ReportsLoaded(summaryReport: summary));
    } catch (e) {
      if (!isSilent) {
        final msg = e is Failure ? e.message : e.toString();
        emit(ReportsError(msg));
      }
    }
  }
}

String _firstDayOfCurrentMonth() {
  final today = DateTime.now();
  return _formatDate(DateTime(today.year, today.month));
}

String _formatDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
