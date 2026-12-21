import '../../data/models/financial_summary_report_model.dart';
import '../repositories/reports_repository.dart';

class GetFinancialSummaryReport {
  final ReportsRepository repository;

  GetFinancialSummaryReport(this.repository);

  Future<FinancialSummaryReportModel> call({String? startDate, String? endDate}) async {
    return await repository.getSummaryReport(startDate: startDate, endDate: endDate);
  }
}
