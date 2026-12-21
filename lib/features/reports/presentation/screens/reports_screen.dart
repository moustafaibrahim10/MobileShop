import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/components/app_empty_view.dart';
import '../../../../shared/components/app_error_view.dart';
import '../../../../shared/components/app_loading.dart';
import '../../data/models/financial_summary_report_model.dart';
import '../cubit/reports_cubit.dart';
import '../cubit/reports_state.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ReportsCubit>();
    _startDate = DateTime.parse(cubit.startDate);
    _endDate = DateTime.parse(cubit.endDate);
    if (cubit.state is ReportsInitial) {
      cubit.loadReports();
    }
  }

  Future<void> _selectReportPeriod() async {
    final l10n = AppLocalizations.of(context)!;
    final dateRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateUtils.dateOnly(DateTime.now()),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      helpText: l10n.selectReportPeriod,
      cancelText: l10n.cancel,
      confirmText: l10n.confirm,
    );
    if (!mounted || dateRange == null) return;

    final startDate = DateUtils.dateOnly(dateRange.start);
    final endDate = DateUtils.dateOnly(dateRange.end);
    setState(() {
      _startDate = startDate;
      _endDate = endDate;
    });
    await context.read<ReportsCubit>().loadReports(
      startDate: _formatApiDate(startDate),
      endDate: _formatApiDate(endDate),
    );
  }

  String _formatApiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _formatDisplayDate(BuildContext context, String value) {
    final date = DateTime.tryParse(value.split('T').first);
    if (date == null) return value;
    return MaterialLocalizations.of(context).formatMediumDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.financialReportsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l10n.retry,
            onPressed: () =>
                context.read<ReportsCubit>().loadReports(isSilent: true),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildPeriodSelector(context, l10n),
          Expanded(
            child: BlocBuilder<ReportsCubit, ReportsState>(
              builder: (context, state) {
                if (state is ReportsInitial || state is ReportsLoading) {
                  return AppLoading(message: l10n.loadingReports);
                }
                if (state is ReportsError) {
                  return AppErrorView(
                    message: state.message,
                    onRetry: () => context.read<ReportsCubit>().loadReports(),
                  );
                }
                if (state is ReportsLoaded) {
                  return _buildReportContent(
                    context,
                    l10n,
                    state.summaryReport,
                  );
                }
                return AppLoading(message: l10n.loadingReports);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(BuildContext context, AppLocalizations l10n) {
    final localizations = MaterialLocalizations.of(context);
    final startDate = localizations.formatMediumDate(_startDate);
    final endDate = localizations.formatMediumDate(_endDate);

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reportPeriod,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.reportDateRange(startDate, endDate),
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _selectReportPeriod,
                icon: const Icon(Icons.date_range_rounded),
                label: Text(l10n.selectReportPeriod),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportContent(
    BuildContext context,
    AppLocalizations l10n,
    FinancialSummaryReportModel summary,
  ) {
    final dailyBreakdown = [...summary.dailyBreakdown]
      ..sort((first, second) => second.date.compareTo(first.date));

    return RefreshIndicator(
      onRefresh: () => context.read<ReportsCubit>().loadReports(isSilent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(l10n.periodSummary, style: AppTextStyles.titleMedium),
          const SizedBox(height: 4),
          Text(
            '${summary.totalTransactions} ${l10n.reportTotalTransactions} • '
            '${summary.totalDays} ${l10n.reportTotalDays}',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  l10n.grossVolume,
                  AppFormatters.formatCurrency(summary.totalGrossVolume),
                  Icons.insights_rounded,
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  l10n.commissions,
                  AppFormatters.formatCurrency(summary.totalCommissionsEarned),
                  Icons.monetization_on_outlined,
                  AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  l10n.expenses,
                  AppFormatters.formatCurrency(
                    summary.totalOperationalExpenses,
                  ),
                  Icons.trending_down_rounded,
                  AppColors.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  l10n.netProfit,
                  AppFormatters.formatCurrency(summary.netProfit),
                  Icons.account_balance_wallet_rounded,
                  summary.netProfit >= 0 ? AppColors.success : AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(l10n.channelStatistics, style: AppTextStyles.titleMedium),
          const SizedBox(height: 12),
          if (summary.channels.isEmpty)
            AppEmptyView(
              title: l10n.noChannelTransactions,
              message: l10n.noChannelTransactionsForPeriod,
            )
          else
            ...summary.channels.map(
              (channel) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  title: Text(
                    channel.channelName,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${l10n.transactionsCount}: ${channel.transactionCount}',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${l10n.gross}: ${AppFormatters.formatCurrency(channel.totalGrossAmount)}',
                        style: AppTextStyles.labelSmall,
                      ),
                      Text(
                        '${l10n.commission}: ${AppFormatters.formatCurrency(channel.totalCommissionEarned)}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text(l10n.dailyBreakdown, style: AppTextStyles.titleMedium),
          const SizedBox(height: 12),
          if (dailyBreakdown.isEmpty)
            AppEmptyView(
              title: l10n.noDailyBreakdown,
              message: l10n.noDailyBreakdownMessage,
            )
          else
            ...dailyBreakdown.map(
              (day) => _buildDailyBreakdownCard(context, l10n, day),
            ),
        ],
      ),
    );
  }

  Widget _buildDailyBreakdownCard(
    BuildContext context,
    AppLocalizations l10n,
    DailyBreakdownItemModel day,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _formatDisplayDate(context, day.date),
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${l10n.transactionsCount}: ${day.transactionCount}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                _buildDailyMetric(
                  l10n.grossVolume,
                  AppFormatters.formatCurrency(day.grossVolume),
                  AppColors.primary,
                ),
                const SizedBox(width: 12),
                _buildDailyMetric(
                  l10n.commissions,
                  AppFormatters.formatCurrency(day.commissions),
                  AppColors.secondary,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _buildDailyMetric(
                  l10n.expenses,
                  AppFormatters.formatCurrency(day.operationalExpenses),
                  AppColors.error,
                ),
                const SizedBox(width: 12),
                _buildDailyMetric(
                  l10n.netProfit,
                  AppFormatters.formatCurrency(day.netProfit),
                  day.netProfit >= 0 ? AppColors.success : AppColors.error,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _buildDailyMetric(
                  l10n.totalEmployeeAdvances,
                  AppFormatters.formatCurrency(day.employeeAdvances),
                  AppColors.textSecondary,
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyMetric(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
