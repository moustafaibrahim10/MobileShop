import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/app_button.dart';
import '../../../../shared/components/app_text_field.dart';
import '../../../accounts/presentation/cubit/accounts_cubit.dart';
import '../../../daily_closing/presentation/cubit/daily_closing_cubit.dart';
import '../../../dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../../reports/presentation/cubit/reports_cubit.dart';
import '../../domain/entities/shop_transaction.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';

class CancelTransactionDialog extends StatefulWidget {
  final ShopTransaction transaction;

  const CancelTransactionDialog({
    super.key,
    required this.transaction,
  });

  static Future<void> show(BuildContext context, ShopTransaction transaction) {
    return showDialog(
      context: context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<TransactionsCubit>()),
          BlocProvider.value(value: context.read<AccountsCubit>()),
          BlocProvider.value(value: context.read<DashboardCubit>()),
          BlocProvider.value(value: context.read<DailyClosingCubit>()),
          BlocProvider.value(value: context.read<ReportsCubit>()),
        ],
        child: CancelTransactionDialog(transaction: transaction),
      ),
    );
  }

  @override
  State<CancelTransactionDialog> createState() => _CancelTransactionDialogState();
}

class _CancelTransactionDialogState extends State<CancelTransactionDialog> {
  final _reasonController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final reason = _reasonController.text.trim();
    setState(() => _isSubmitting = true);

    final txCubit = context.read<TransactionsCubit>();
    final dailyClosingCubit = context.read<DailyClosingCubit>();
    final reportsCubit = context.read<ReportsCubit>();

    await txCubit.cancelTransactionItem(
      transactionId: widget.transaction.id,
      reason: reason,
    );

    if (mounted) {
      if (txCubit.state is TransactionsError) {
        final err = (txCubit.state as TransactionsError).message;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), backgroundColor: AppColors.error),
        );
        setState(() => _isSubmitting = false);
      } else {
        SyncCoordinator.instance.syncAll(isSilent: true);
        await Future.wait([
          dailyClosingCubit.loadDailyClosingData(),
          reportsCubit.loadReports(),
        ]);

        if (mounted) {
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.remove_circle_outline_rounded, color: AppColors.error),
          ),
          const SizedBox(width: 12),
          Text(l10n.cancelTransaction, style: AppTextStyles.titleMedium),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.cancelReason,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: l10n.cancelReason,
              hint: '...e.g',
              controller: _reasonController,
              validator: (val) => val == null || val.trim().isEmpty ? l10n.requiredField : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        AppButton(
          text: l10n.confirm,
          backgroundColor: AppColors.error,
          isLoading: _isSubmitting,
          onPressed: _isSubmitting ? null : _submit,
        ),
      ],
    );
  }
}
