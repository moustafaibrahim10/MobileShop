import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/app_error_view.dart';
import '../../../../shared/components/app_loading.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../transactions/presentation/widgets/transaction_card.dart';
import '../../../transactions/presentation/cubit/transactions_cubit.dart';
import '../../../transactions/presentation/screens/transaction_details_screen.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/balance_summary.dart';
import '../widgets/quick_actions.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<DashboardCubit>();
    if (cubit.state is DashboardInitial) {
      cubit.loadDashboardData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            String shopName = l10n.appTitle;
            String userRole = '';
            if (authState is Authenticated) {
              shopName = authState.user.shopName;
              userRole = authState.user.role.displayName;
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shopName, style: AppTextStyles.titleMedium),
                if (userRole.isNotEmpty)
                  Text(
                    userRole,
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                  ),
              ],
            );
          },
        ),
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardInitial || state is DashboardLoading) {
            return AppLoading(message: l10n.loadingDashboard);
          } else if (state is DashboardError) {
            return AppErrorView(
              message: state.message,
              onRetry: () => context.read<DashboardCubit>().loadDashboardData(),
            );
          } else if (state is DashboardLoaded) {
            return RefreshIndicator(
              onRefresh: () async => context.read<DashboardCubit>().loadDashboardData(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BalanceSummaryWidget(
                      totalCashDrawerBalance: state.totalCashDrawerBalance,
                      grossVolume: state.dailyReport.totalGrossVolume,
                      netProfit: state.dailyReport.netProfit,
                    ),
                    const SizedBox(height: 24),
                    const QuickActionsWidget(),
                    const SizedBox(height: 28),
                    SectionHeader(
                      title: l10n.recentTransactions,
                      actionTitle: l10n.viewAll,
                      onActionTap: () => Navigator.pushNamed(context, Routes.transactions),
                    ),
                    const SizedBox(height: 12),
                    if (state.recentTransactions.isEmpty)
                      Text(l10n.noRecentTransactions)
                    else
                      ...state.recentTransactions.map(
                        (tx) => TransactionCard(
                          transaction: tx,
                          onTap: () async {
                            try {
                              final details = await context.read<TransactionsCubit>().loadTransactionDetails(tx.id);
                              if (!context.mounted) return;
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TransactionDetailsScreen(transaction: details),
                                ),
                              );
                            } catch (_) {
                              if (!context.mounted) return;
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TransactionDetailsScreen(transaction: tx),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          }
          return AppLoading(message: l10n.loadingDashboard);
        },
      ),
    );
  }
}
