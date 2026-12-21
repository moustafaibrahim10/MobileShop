import 'package:flutter_test/flutter_test.dart';
import 'package:flow/features/reports/data/models/daily_report_model.dart';
import 'package:flow/features/reports/data/models/financial_summary_report_model.dart';
import 'package:flow/features/reports/domain/repositories/reports_repository.dart';
import 'package:flow/features/reports/domain/usecases/get_financial_summary_report.dart';
import 'package:flow/features/reports/presentation/cubit/reports_cubit.dart';

void main() {
  test(
    'keeps the selected period when reports are silently refreshed',
    () async {
      final repository = _RecordingReportsRepository();
      final cubit = ReportsCubit(
        getFinancialSummaryReport: GetFinancialSummaryReport(repository),
      );

      await cubit.loadReports(startDate: '2026-12-01', endDate: '2026-12-20');
      await cubit.loadReports(isSilent: true);

      expect(repository.requestedRanges, [
        ('2026-12-01', '2026-12-20'),
        ('2026-12-01', '2026-12-20'),
      ]);
      expect(cubit.startDate, '2026-12-01');
      expect(cubit.endDate, '2026-12-20');

      await cubit.close();
    },
  );
}

class _RecordingReportsRepository implements ReportsRepository {
  final List<(String?, String?)> requestedRanges = [];

  @override
  Future<DailyReportModel> getDailyReport({String? date}) {
    throw UnimplementedError();
  }

  @override
  Future<FinancialSummaryReportModel> getSummaryReport({
    String? startDate,
    String? endDate,
  }) async {
    requestedRanges.add((startDate, endDate));
    return const FinancialSummaryReportModel(
      startDate: '',
      endDate: '',
      totalDays: 0,
      totalTransactions: 0,
      totalGrossVolume: 0,
      totalCommissionsEarned: 0,
      totalOperationalExpenses: 0,
      netProfit: 0,
      totalEmployeeAdvances: 0,
      channels: [],
      operationalExpensesByCategory: [],
      employeeAdvancesByEmployee: [],
      dailyBreakdown: [],
    );
  }
}
