import '../../data/models/daily_report_model.dart';
import '../../data/models/financial_summary_report_model.dart';

abstract class ReportsRepository {
  Future<DailyReportModel> getDailyReport({String? date});
  Future<FinancialSummaryReportModel> getSummaryReport({String? startDate, String? endDate});
}
