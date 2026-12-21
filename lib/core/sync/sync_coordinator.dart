import 'dart:async';
import 'package:flutter/widgets.dart';
import '../../features/accounts/presentation/cubit/accounts_cubit.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../features/reports/presentation/cubit/reports_cubit.dart';
import '../../features/transactions/presentation/cubit/transactions_cubit.dart';
import '../di/injection.dart';

class SyncCoordinator with WidgetsBindingObserver {
  static SyncCoordinator? _instance;
  static SyncCoordinator get instance => _instance ??= sl<SyncCoordinator>();

  Timer? _pollingTimer;
  static const Duration _pollingInterval = Duration(seconds: 45);
  bool _isRunning = false;

  void initialize() {
    WidgetsBinding.instance.addObserver(this);
    start();
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _startTimer();
  }

  void stop() {
    _isRunning = false;
    _stopTimer();
  }

  void _startTimer() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(_pollingInterval, (_) {
      syncAll(isSilent: true);
    });
  }

  void _stopTimer() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  Future<void> syncAll({bool isSilent = true}) async {
    if (sl.isRegistered<AuthCubit>()) {
      final authState = sl<AuthCubit>().state;
      if (authState is! Authenticated) return;
    }

    final futures = <Future<void>>[];

    if (sl.isRegistered<DashboardCubit>()) {
      futures.add(sl<DashboardCubit>().loadDashboardData(isSilent: isSilent));
    }
    if (sl.isRegistered<AccountsCubit>()) {
      futures.add(sl<AccountsCubit>().loadAccounts(isSilent: isSilent));
    }
    if (sl.isRegistered<TransactionsCubit>()) {
      futures.add(sl<TransactionsCubit>().loadTransactions(isSilent: isSilent));
    }
    if (sl.isRegistered<ReportsCubit>()) {
      futures.add(sl<ReportsCubit>().loadReports(isSilent: isSilent));
    }

    await Future.wait(futures);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _stopTimer();
    } else if (state == AppLifecycleState.resumed) {
      if (_isRunning) {
        _startTimer();
        syncAll(isSilent: true);
      }
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stop();
  }
}
