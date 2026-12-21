import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/components/app_button.dart';
import '../../../../shared/components/app_dialog.dart';
import '../../../../shared/components/app_error_view.dart';
import '../../../../shared/components/app_loading.dart';
import '../../../../shared/components/app_text_field.dart';
import '../cubit/daily_closing_cubit.dart';
import '../cubit/daily_closing_state.dart';

class DailyClosingScreen extends StatefulWidget {
  const DailyClosingScreen({super.key});

  @override
  State<DailyClosingScreen> createState() => _DailyClosingScreenState();
}

class _DailyClosingScreenState extends State<DailyClosingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _actualCashController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<DailyClosingCubit>();
    if (cubit.state is DailyClosingInitial) {
      cubit.loadDailyClosingData();
    }
  }

  @override
  void dispose() {
    _actualCashController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context, String date, double expectedCash) {
    final l10n = AppLocalizations.of(context)!;
    if (_formKey.currentState!.validate()) {
      final actual = double.tryParse(_actualCashController.text.trim()) ?? 0.0;
      final diff = actual - expectedCash;
      final notes = _notesController.text.trim();

      if (diff != 0 && notes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('برجاء إدخال ملاحظات عند وجود فرق في التقفيل'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      AppDialog.show(
        context,
        title: l10n.confirmShiftClosing,
        content: l10n.confirmShiftClosingBody(
          AppFormatters.formatCurrency(expectedCash),
          AppFormatters.formatCurrency(actual),
          AppFormatters.formatCurrency(diff),
        ),
        onConfirm: () {
          context.read<DailyClosingCubit>().submitShiftClosing(
                date: date,
                actualCashBalance: actual,
                notes: notes.isNotEmpty ? notes : null,
              );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dailyRegisterClosing),
      ),
      body: BlocConsumer<DailyClosingCubit, DailyClosingState>(
        listener: (context, state) {
          if (state is DailyClosingSubmittedSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.shiftClosingSuccess), backgroundColor: AppColors.secondary),
            );
            _actualCashController.clear();
            _notesController.clear();
          }
        },
        builder: (context, state) {
          if (state is DailyClosingInitial || state is DailyClosingLoading) {
            return AppLoading(message: l10n.loadingShiftClosing);
          } else if (state is DailyClosingError) {
            return AppErrorView(
              message: state.message,
              onRetry: () => context.read<DailyClosingCubit>().loadDailyClosingData(),
            );
          } else if (state is DailyClosingLoaded) {
            final preview = state.preview;
            final history = state.history;

            final expectedTotal = preview.totalDrawerExpectedCash;
            final actualInput = double.tryParse(_actualCashController.text.trim()) ?? expectedTotal;
            final variance = actualInput - expectedTotal;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.dailyExpectedCash,
                                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.textMuted),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(preview.date, style: AppTextStyles.labelSmall.copyWith(color: Colors.white70)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppFormatters.formatCurrency(expectedTotal),
                            style: AppTextStyles.numberXLarge.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _buildMetric(isArabic ? 'الرصيد الافتتاحي' : 'Opening Balance', preview.openingBalance),
                        _buildMetric(isArabic ? 'التدفقات الداخلة' : 'Inflows', preview.totalInflows),
                        _buildMetric(isArabic ? 'التدفقات الخارجة' : 'Outflows', preview.totalOutflows),
                        _buildMetric(isArabic ? 'العمولات' : 'Commissions', preview.totalCommissions),
                        _buildMetric(isArabic ? 'المصروفات' : 'Expenses', preview.totalExpenses),
                        _buildMetric(isArabic ? 'السلف' : 'Advances', preview.totalAdvances),
                        _buildMetric(isArabic ? 'دخل الدرج' : 'Drawer Income', preview.totalDrawerIncome),
                        _buildMetric(isArabic ? 'صافي الربح' : 'Net Profit', preview.netProfit),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Accounts Breakdown Preview
                    Text(l10n.accountsMovementSummary, style: AppTextStyles.titleMedium),
                    const SizedBox(height: 12),
                    ...preview.accounts.map((acc) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        child: ListTile(
                          title: Text(acc.accountName, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            l10n.accountMovementDetails(
                              AppFormatters.formatCurrency(acc.openingBalance),
                              AppFormatters.formatCurrency(acc.totalCashIn),
                              AppFormatters.formatCurrency(acc.totalCashOut),
                            ),
                            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(l10n.expected, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted)),
                              Text(
                                AppFormatters.formatCurrency(acc.expectedBalance),
                                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.secondary),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 24),

                    // Closing Submission Form
                    Text(l10n.physicalCashCount, style: AppTextStyles.titleMedium),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: l10n.actualCashCounted,
                      hint: expectedTotal.toStringAsFixed(2),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      controller: _actualCashController,
                      onChanged: (_) => setState(() {}),
                      validator: (val) => AppValidators.validateNumber(val, l10n.actualCashCounted),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: l10n.closingNotes,
                      hint: l10n.closingNotesHint,
                      controller: _notesController,
                    ),
                    const SizedBox(height: 16),

                    // Live Variance Indicator
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: (variance == 0 ? AppColors.secondary : (variance > 0 ? AppColors.success : AppColors.error)).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.varianceDiscrepancy,
                              style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              AppFormatters.formatCurrency(variance),
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: variance == 0 ? AppColors.secondary : (variance > 0 ? AppColors.success : AppColors.error),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    AppButton(
                      text: l10n.submitRegisterClosing,
                      onPressed: () => _submit(context, preview.date, expectedTotal),
                    ),
                    const SizedBox(height: 36),

                    // Shift Closing History
                    Text(l10n.shiftClosingHistory, style: AppTextStyles.titleMedium),
                    const SizedBox(height: 12),
                    if (history.isEmpty)
                      Text(l10n.noShiftHistory)
                    else
                      ...history.take(10).map((rec) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          child: ListTile(
                            title: Text('${rec.accountName} (${rec.date})', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.shiftHistoryDetails(
                                    rec.closedBy,
                                    AppFormatters.formatCurrency(rec.expectedBalance),
                                    AppFormatters.formatCurrency(rec.actualBalance),
                                  ),
                                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                                ),
                                Text(
                                  '${isArabic ? 'المعاملات' : 'Transactions'}: ${rec.transactionCount}  |  ${isArabic ? 'صافي الربح' : 'Net profit'}: ${AppFormatters.formatCurrency(rec.netProfit)}',
                                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                            leading: isArabic
                                ? SizedBox(
                                    width: 100,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerRight,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            isArabic ? 'صافي الربح' : 'Net Profit',
                                            textAlign: TextAlign.right,
                                            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted),
                                          ),
                                          Text(
                                            AppFormatters.formatCurrency(rec.netProfit),
                                            style: AppTextStyles.bodyMedium.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: rec.netProfit >= 0 ? AppColors.success : AppColors.error,
                                            ),
                                          ),
                                          Text(
                                            '${isArabic ? 'الفرق' : 'Difference'}: ${AppFormatters.formatCurrency(rec.difference)}',
                                            style: AppTextStyles.labelSmall.copyWith(
                                              color: rec.difference == 0
                                                  ? AppColors.secondary
                                                  : (rec.difference > 0 ? AppColors.success : AppColors.error),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : SizedBox(
                              width: 100,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      isArabic ? 'صافي الربح' : 'Net Profit',
                                      textAlign: TextAlign.right,
                                      style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted),
                                    ),
                                    Text(
                                      AppFormatters.formatCurrency(rec.netProfit),
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: rec.netProfit >= 0 ? AppColors.success : AppColors.error,
                                      ),
                                    ),
                                    Text(
                                      '${isArabic ? 'الفرق' : 'Difference'}: ${AppFormatters.formatCurrency(rec.difference)}',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: rec.difference == 0
                                            ? AppColors.secondary
                                            : (rec.difference > 0 ? AppColors.success : AppColors.error),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            );
          }
          return AppLoading(message: l10n.loadingShiftClosing);
        },
      ),
    );
  }

  Widget _buildMetric(String label, double value) {
    return SizedBox(
      width: 155,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.labelSmall),
            const SizedBox(height: 5),
            Text(AppFormatters.formatCurrency(value), style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
