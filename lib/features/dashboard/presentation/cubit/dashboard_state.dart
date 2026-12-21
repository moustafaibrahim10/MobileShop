import 'package:equatable/equatable.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../../reports/data/models/daily_report_model.dart';
import '../../../transactions/domain/entities/shop_transaction.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final List<Account> accounts;
  final DailyReportModel dailyReport;
  final List<ShopTransaction> recentTransactions;

  const DashboardLoaded({
    required this.accounts,
    required this.dailyReport,
    required this.recentTransactions,
  });

  double get totalCashDrawerBalance {
    return accounts.where((a) => a.isCashDrawer).fold(0.0, (sum, a) => sum + a.currentBalance);
  }

  double get totalAssetAccountsBalance {
    return accounts.where((a) => !a.isCashDrawer).fold(0.0, (sum, a) => sum + a.currentBalance);
  }

  @override
  List<Object?> get props => [accounts, dailyReport, recentTransactions];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
