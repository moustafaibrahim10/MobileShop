import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../shared/components/app_button.dart';
import '../../../../shared/components/app_dialog.dart';
import '../../../../shared/components/app_text_field.dart';
import '../../../auth/domain/entities/authenticated_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../accounts/presentation/cubit/accounts_cubit.dart';
import '../../domain/entities/shop_transaction.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';
import '../utils/transaction_type_label.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final ShopTransaction? transaction;

  const TransactionDetailsScreen({super.key, this.transaction});

  void _showCancelDialog(
    BuildContext context,
    ShopTransaction tx,
    bool isArabic,
  ) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            isArabic ? 'إلغاء وتصحيح المعاملة' : 'Cancel Transaction',
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.error,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isArabic
                    ? 'هل أنت تأكد من إلغاء هذه المعاملة؟ سيتم عكس جميع التأثيرات والقيود المالية على الحسابات.'
                    : 'Are you sure you want to cancel this transaction? All ledger movements will be reversed.',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: reasonController,
                label: isArabic
                    ? 'سبب الإلغاء (مطلوب)'
                    : 'Cancellation Reason (Required)',
                hint: isArabic
                    ? 'مثال: إدخال مبلغ خاطئ، إلغاء العميل...'
                    : 'e.g. Wrong amount entry...',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(isArabic ? 'تراجع' : 'Back'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () {
                final reason = reasonController.text.trim();
                if (reason.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isArabic
                            ? 'برجاء كتابة سبب الإلغاء'
                            : 'Please enter reason',
                      ),
                    ),
                  );
                  return;
                }
                Navigator.of(dialogContext).pop();
                context.read<TransactionsCubit>().cancelTransactionItem(
                  transactionId: tx.id,
                  reason: reason,
                );
              },
              child: Text(
                isArabic ? 'تأكيد الإلغاء' : 'Confirm Cancel',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final accountsState = context.watch<AccountsCubit>().state;
    final authState = context.watch<AuthCubit>().state;
    final isManager =
        authState is Authenticated &&
        (authState.user.role == UserRole.manager ||
            authState.user.role == UserRole.superAdmin);

    final routeArguments = ModalRoute.of(context)?.settings.arguments;
    final tx =
        transaction ??
        (routeArguments is ShopTransaction ? routeArguments : null);

    if (tx == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.transactionDetails)),
        body: Center(
          child: Text(
            isArabic ? 'لم يتم العثور على المعاملة' : 'Transaction not found',
          ),
        ),
      );
    }

    final isCancelled = tx.isCancelled;
    final typeName =
        localizedCashTransactionTypeName(
          transaction: tx,
          l10n: l10n,
          isArabic: isArabic,
          accountsState: accountsState,
        ) ??
        localizedBillPaymentNameForTransaction(
          transaction: tx,
          l10n: l10n,
          isArabic: isArabic,
          accountsState: accountsState,
        ) ??
        tx.type.displayName;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.transactionDetails)),
      body: BlocListener<TransactionsCubit, TransactionsState>(
        listener: (context, state) async {
          if (state is TransactionOperationSuccess) {
            await SyncCoordinator.instance.syncAll(isSilent: true);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.of(context).pop();
          } else if (state is TransactionsError) {
            AppDialog.show(
              context,
              title: isArabic ? 'خطأ' : 'Error',
              content: state.message,
              isDestructive: true,
              onConfirm: () {},
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isCancelled
                              ? AppColors.errorBg
                              : AppColors.successBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isCancelled
                              ? (isArabic ? 'ملغاة' : 'Cancelled')
                              : typeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isCancelled
                                ? AppColors.error
                                : AppColors.success,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        AppFormatters.formatIsoDateTime(tx.createdAtUtc),
                        maxLines: 2,
                        textAlign: TextAlign.end,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  typeName,
                  style: AppTextStyles.titleMedium.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 8),
                Text(
                  AppFormatters.formatCurrency(tx.grossAmount),
                  style: AppTextStyles.numberXLarge.copyWith(
                    color: isCancelled
                        ? AppColors.textSecondary
                        : AppColors.success,
                    decoration: isCancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 24),
                const Divider(color: AppColors.border),
                const SizedBox(height: 16),
                _buildDetailRow(
                  'Transaction ID',
                  tx.id.substring(0, tx.id.length > 8 ? 8 : tx.id.length),
                ),
                if (tx.transactionNumber != null &&
                    tx.transactionNumber!.isNotEmpty)
                  _buildDetailRow(
                    isArabic ? 'رقم المعاملة' : 'Transaction Number',
                    tx.transactionNumber!,
                  ),
                if (tx.commissionAmount > 0)
                  _buildDetailRow(
                    isArabic ? 'العمولة' : 'Commission',
                    AppFormatters.formatCurrency(tx.commissionAmount),
                  ),
                _buildDetailRow(
                  isArabic ? 'الصافي' : 'Net Amount',
                  AppFormatters.formatCurrency(tx.netAmount),
                ),
                if (tx.customerPhoneNumber != null &&
                    tx.customerPhoneNumber!.isNotEmpty)
                  _buildDetailRow(
                    isArabic ? 'رقم العميل' : 'Customer Phone',
                    tx.customerPhoneNumber!,
                  ),
                if (tx.customerName != null && tx.customerName!.isNotEmpty)
                  _buildDetailRow(
                    isArabic ? 'اسم العميل' : 'Customer Name',
                    tx.customerName!,
                  ),
                if (tx.employeeName != null && tx.employeeName!.isNotEmpty)
                  _buildDetailRow(
                    isArabic ? 'الموظف' : 'Recorded By',
                    tx.employeeName!,
                  ),
                if (tx.referenceTransactionNumber != null &&
                    tx.referenceTransactionNumber!.isNotEmpty)
                  _buildDetailRow(
                    isArabic ? 'رقم مرجعي' : 'Ref Number',
                    tx.referenceTransactionNumber!,
                  ),
                if (tx.movements.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    isArabic ? 'حركة الحسابات' : 'Account Movements',
                    style: AppTextStyles.labelSmall,
                  ),
                  const SizedBox(height: 8),
                  ...tx.movements.map(
                    (movement) => _buildDetailRow(
                      movement.accountName,
                      '${movement.amount >= 0 ? '+' : ''}${AppFormatters.formatCurrency(movement.amount)}',
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(l10n.notes, style: AppTextStyles.labelSmall),
                const SizedBox(height: 4),
                Text(
                  (tx.notes != null && tx.notes!.isNotEmpty)
                      ? tx.notes!
                      : (isArabic ? 'لا يوجد ملاحظات' : 'No notes'),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (isManager && !isCancelled) ...[
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      text: isArabic
                          ? 'إلغاء وتصحيح المعاملة'
                          : 'Cancel & Reverse Transaction',
                      isOutlined: true,
                      backgroundColor: AppColors.error,
                      onPressed: () => _showCancelDialog(context, tx, isArabic),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.labelMedium),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
