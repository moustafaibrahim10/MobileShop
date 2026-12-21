import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/account.dart';
import '../cubit/accounts_cubit.dart';

class AccountCard extends StatelessWidget {
  final Account account;
  final bool isCashier;
  final VoidCallback? onTap;
  final VoidCallback? onDecommission;

  const AccountCard({
    super.key,
    required this.account,
    this.isCashier = false,
    this.onTap,
    this.onDecommission,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typeColor = _getTypeColor(account.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: account.isActive
              ? AppColors.border
              : AppColors.border.withValues(alpha: 0.4),
          width: 0.6,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 18,
            offset: Offset(0, 6),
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
            padding: const EdgeInsets.all(18.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: typeColor.withValues(alpha: 0.2), width: 0.6),
                      ),
                      child: Icon(_getTypeIcon(account.type), color: typeColor, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  account.name,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: (account.isActive ? AppColors.secondary : AppColors.textMuted).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  account.isActive ? l10n.activeStatus : l10n.inactiveStatus,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: account.isActive ? AppColors.secondary : AppColors.textMuted,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${l10n.typeLabel}: ${account.type} • ${l10n.providerLabel}: ${account.provider}',
                            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if (!isCashier)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.scale(
                            scale: 0.8,
                            child: CupertinoSwitch(
                              value: account.isActive,
                              activeTrackColor: AppColors.secondary,
                              onChanged: (val) {
                                HapticFeedback.selectionClick();
                                context.read<AccountsCubit>().toggleAccountStatus(account.id, account.isActive);
                              },
                            ),
                          ),
                          if (onDecommission != null && !account.isCashDrawer)
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
                              tooltip: 'حذف الحساب',
                              onPressed: onDecommission,
                            ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(height: 0.8, color: AppColors.border.withValues(alpha: 0.6)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.openingBalance,
                            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppFormatters.formatCurrency(account.openingBalance),
                              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            l10n.currentLiveBalance,
                            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              AppFormatters.formatCurrency(account.currentBalance),
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: account.currentBalance >= 0 ? AppColors.secondary : AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    final lower = type.toLowerCase();
    if (lower.contains('cash') || lower.contains('drawer')) {
      return AppColors.secondary;
    } else if (lower.contains('vodafone')) {
      return const Color(0xFFE60000);
    } else if (lower.contains('fawry')) {
      return const Color(0xFFFFB800);
    } else {
      return AppColors.primary;
    }
  }

  IconData _getTypeIcon(String type) {
    final lower = type.toLowerCase();
    if (lower.contains('cash') || lower.contains('drawer')) {
      return CupertinoIcons.money_dollar_circle_fill;
    } else if (lower.contains('vodafone')) {
      return CupertinoIcons.device_phone_portrait;
    } else if (lower.contains('fawry')) {
      return CupertinoIcons.doc_text_fill;
    } else {
      return CupertinoIcons.creditcard_fill;
    }
  }
}
