import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../accounts/presentation/cubit/accounts_cubit.dart';
import '../../domain/entities/shop_transaction.dart';
import '../../domain/entities/transaction_type.dart';
import '../utils/transaction_type_label.dart';
import 'cancel_transaction_dialog.dart';

class TransactionCard extends StatelessWidget {
  final ShopTransaction transaction;
  final VoidCallback? onTap;

  const TransactionCard({super.key, required this.transaction, this.onTap});

  String _getTypeLocalizedName(
    TransactionType type,
    AppLocalizations l10n,
    bool isArabic,
  ) {
    switch (type) {
      case TransactionType.vodafoneWithdrawal:
        return l10n.typeVodafoneWithdrawal;
      case TransactionType.vodafoneTransferExtra:
        return l10n.typeVodafoneTransfer;
      case TransactionType.fawryBill:
        return l10n.typeFawryBill;
      case TransactionType.fawryCashOut:
        return isArabic ? 'سحب بالفيزا (فوري)' : 'Fawry Card Cash-Out';
      case TransactionType.saleCash:
        return l10n.typeSaleCash;
      case TransactionType.expense:
        return l10n.typeExpense;
      case TransactionType.employeeAdvance:
        return l10n.typeEmployeeAdvance;
      case TransactionType.drawerIncome:
        return isArabic ? 'إيداع سيولة بالدرج' : 'Drawer Income';
      case TransactionType.rechargeAsset:
        return isArabic ? 'شحن محفظة / مكنة' : 'Recharge Asset';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final accountsState = context.watch<AccountsCubit>().state;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: transaction.isCancelled
              ? AppColors.error.withValues(alpha: 0.3)
              : AppColors.border,
          width: 0.6,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color:
                            (transaction.isCancelled
                                    ? AppColors.error
                                    : AppColors.secondary)
                                .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        transaction.isCancelled
                            ? CupertinoIcons.xmark_circle_fill
                            : CupertinoIcons.doc_text_fill,
                        color: transaction.isCancelled
                            ? AppColors.error
                            : AppColors.secondary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  localizedCashTransactionTypeName(
                                        transaction: transaction,
                                        l10n: l10n,
                                        isArabic: isArabic,
                                        accountsState: accountsState,
                                      ) ??
                                      localizedBillPaymentNameForTransaction(
                                        transaction: transaction,
                                        l10n: l10n,
                                        isArabic: isArabic,
                                        accountsState: accountsState,
                                      ) ??
                                      _getTypeLocalizedName(
                                        transaction.type,
                                        l10n,
                                        isArabic,
                                      ),
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    decoration: transaction.isCancelled
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (transaction.isCancelled) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.error.withValues(
                                      alpha: 0.14,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isArabic ? 'ملغاة' : 'Cancelled',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.error,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppFormatters.formatIsoDateTime(
                              transaction.createdAtUtc,
                            ),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppFormatters.formatCurrency(transaction.netAmount),
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: transaction.isCancelled
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (transaction.customerPhoneNumber != null ||
                    transaction.customerName != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    '${l10n.customerName}: ${transaction.customerName ?? ''} (${transaction.customerPhoneNumber ?? ''})',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (transaction.notes != null &&
                    transaction.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.notes}: ${transaction.notes}',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
                if (!transaction.isCancelled) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        CancelTransactionDialog.show(context, transaction);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              CupertinoIcons.minus_circle,
                              size: 14,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.cancelTransaction,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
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
}
