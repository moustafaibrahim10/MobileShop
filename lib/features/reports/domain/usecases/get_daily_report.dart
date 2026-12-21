import '../../data/models/daily_report_model.dart';
import '../repositories/reports_repository.dart';

class GetDailyReport {
  final ReportsRepository repository;

  GetDailyReport(this.repository);

  Future<DailyReportModel> call({String? date}) async {
    return await repository.getDailyReport(date: date);
  }
}
