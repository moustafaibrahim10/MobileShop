import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../accounts/domain/usecases/get_accounts.dart';
import '../../../reports/data/models/daily_report_model.dart';
import '../../../reports/domain/usecases/get_daily_report.dart';
import '../../../transactions/domain/usecases/get_transactions.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final GetAccounts getAccounts;
  final GetDailyReport getDailyReport;
  final GetTransactions getTransactions;

  DashboardCubit({
    required this.getAccounts,
    required this.getDailyReport,
    required this.getTransactions,
  }) : super(DashboardInitial());

  Future<void> loadDashboardData({bool isSilent = false}) async {
    if (!isSilent && state is! DashboardLoaded) {
      emit(DashboardLoading());
    }
    try {
      final accountsFuture = getAccounts();
      final transactionsFuture = getTransactions(pageSize: 5);

      DailyReportModel dailyReport;
      try {
        final dailyDate = DateTime.now().toUtc().toIso8601String().split('T').first;
        dailyReport = await getDailyReport(date: dailyDate);
      } catch (_) {
        dailyReport = const DailyReportModel(
          date: '',
          totalTransactions: 0,
          totalGrossVolume: 0,
          totalCommissionsEarned: 0,
          totalOperationalExpenses: 0,
          netProfit: 0,
          totalEmployeeAdvances: 0,
          channels: [],
          operationalExpensesByCategory: [],
          employeeAdvancesByEmployee: [],
          totalDrawerCashIn: 0,
          totalDrawerCashOut: 0,
          drawerClosingDiscrepancy: 0,
        );
      }

      final accounts = await accountsFuture;
      final transactions = await transactionsFuture;

      emit(DashboardLoaded(
        accounts: accounts,
        dailyReport: dailyReport,
        recentTransactions: transactions.transactions,
      ));
    } catch (e) {
      if (!isSilent) {
        final msg = e is Failure ? e.message : e.toString();
        emit(DashboardError(msg));
      }
    }
  }
}
