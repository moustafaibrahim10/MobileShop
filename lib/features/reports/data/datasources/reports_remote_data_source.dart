import '../../../../core/network/api_client.dart';
import '../models/daily_report_model.dart';
import '../models/financial_summary_report_model.dart';

abstract class ReportsRemoteDataSource {
  Future<DailyReportModel> getDailyReport({String? date});
  Future<FinancialSummaryReportModel> getSummaryReport({String? startDate, String? endDate});
}

class ReportsRemoteDataSourceImpl implements ReportsRemoteDataSource {
  final ReportsApiService apiService;

  ReportsRemoteDataSourceImpl(this.apiService);

  @override
  Future<DailyReportModel> getDailyReport({String? date}) async {
    return await apiService.getDailyReport(date);
  }

  @override
  Future<FinancialSummaryReportModel> getSummaryReport({String? startDate, String? endDate}) async {
    return await apiService.getSummaryReport(startDate, endDate);
  }
}
