import '../../../../core/error/error_handler.dart';
import '../../domain/repositories/reports_repository.dart';
import '../datasources/reports_remote_data_source.dart';
import '../models/daily_report_model.dart';
import '../models/financial_summary_report_model.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  final ReportsRemoteDataSource remoteDataSource;

  ReportsRepositoryImpl(this.remoteDataSource);

  @override
  Future<DailyReportModel> getDailyReport({String? date}) async {
    try {
      return await remoteDataSource.getDailyReport(date: date);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<FinancialSummaryReportModel> getSummaryReport({String? startDate, String? endDate}) async {
    try {
      return await remoteDataSource.getSummaryReport(startDate: startDate, endDate: endDate);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }
}
