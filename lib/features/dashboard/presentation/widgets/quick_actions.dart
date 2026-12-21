import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

import '../../../auth/domain/entities/authenticated_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter/material.dart';
import '../../../../shared/components/app_dialog.dart';

class QuickActionsWidget extends StatelessWidget {
  const QuickActionsWidget({super.key});

  void _showAccessDeniedDialog(BuildContext context, bool isArabic, {required bool isReports}) {
    AppDialog.show(
      context,
      title: isArabic ? 'غير مصرح لك بالدخول' : 'Access Denied',
      content: isReports
          ? (isArabic
              ? 'غير مصرح لك بالدخول لهذه التقارير، مخصصة لصلاحيات المدير فقط.'
              : 'You are not authorized to access these reports. Manager permissions required.')
          : (isArabic
              ? 'غير مصرح لك بالدخول لهذه اليومية، مخصصة لصلاحيات المدير فقط.'
              : 'You are not authorized to access daily closing. Manager permissions required.'),
      icon: Icons.lock_outline_rounded,
      isDestructive: true,
      confirmText: isArabic ? 'حسناً، فهمت' : 'Got it',
      cancelText: isArabic ? 'إغلاق' : 'Close',
      onConfirm: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final authState = context.watch<AuthCubit>().state;
    final isManager = authState is Authenticated &&
        (authState.user.role == UserRole.manager || authState.user.role == UserRole.superAdmin);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _QuickActionButton(
          title: l10n.newTransaction,
          icon: CupertinoIcons.plus_circle_fill,
          color: AppColors.iosSystemBlue,
          onTap: () => Navigator.pushNamed(context, Routes.addTransaction),
        ),
        _QuickActionButton(
          title: l10n.tabAccounts,
          icon: CupertinoIcons.creditcard_fill,
          color: AppColors.secondary,
          onTap: () => Navigator.pushNamed(context, Routes.accounts),
        ),
        _QuickActionButton(
          title: l10n.dailyClosing,
          icon: CupertinoIcons.money_dollar_circle_fill,
          color: AppColors.warning,
          onTap: () {
            if (isManager) {
              Navigator.pushNamed(context, Routes.dailyClosing);
            } else {
              _showAccessDeniedDialog(context, isArabic, isReports: false);
            }
          },
        ),
        _QuickActionButton(
          title: l10n.tabReports,
          icon: CupertinoIcons.chart_bar_square_fill,
          color: AppColors.iosIndigo,
          onTap: () {
            if (isManager) {
              Navigator.pushNamed(context, Routes.reports);
            } else {
              _showAccessDeniedDialog(context, isArabic, isReports: true);
            }
          },
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<_QuickActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Column(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: widget.color.withValues(alpha: 0.22), width: 0.8),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(widget.icon, color: widget.color, size: 26),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 72,
              child: Text(
                widget.title,
                style: AppTextStyles.labelSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
