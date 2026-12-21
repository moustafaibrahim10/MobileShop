import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/error_formatter.dart';
import '../../../../shared/components/app_button.dart';
import '../../../../shared/components/app_dialog.dart';
import '../../../../shared/components/app_text_field.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../../accounts/presentation/cubit/accounts_cubit.dart';
import '../../../accounts/presentation/cubit/accounts_state.dart';
import '../../../daily_closing/presentation/cubit/daily_closing_cubit.dart';
import '../../../reports/presentation/cubit/reports_cubit.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';

class RechargeAssetDialog extends StatefulWidget {
  const RechargeAssetDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<TransactionsCubit>()),
          BlocProvider.value(value: context.read<AccountsCubit>()),
          BlocProvider.value(value: context.read<DailyClosingCubit>()),
          BlocProvider.value(value: context.read<ReportsCubit>()),
        ],
        child: const RechargeAssetDialog(),
      ),
    );
  }

  @override
  State<RechargeAssetDialog> createState() => _RechargeAssetDialogState();
}

class _RechargeAssetDialogState extends State<RechargeAssetDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  final _notesController = TextEditingController();

  Account? _selectedTargetAccount;
  Account? _selectedDrawerAccount;
  bool _isFromDrawer = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    if (_selectedTargetAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabic ? 'برجاء اختيار المكنة أو المحفظة المراد شحنها' : 'Select target account')),
      );
      return;
    }

    if (_isFromDrawer && _selectedDrawerAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabic ? 'برجاء اختيار درج النقدية للشحن' : 'Select a drawer account for this recharge')),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final notes = _notesController.text.trim();
    final referenceNumber = _referenceController.text.trim();
    final targetName = _selectedTargetAccount!.name;
    final isFromDrawer = _isFromDrawer;

    setState(() => _isSubmitting = true);

    final txCubit = context.read<TransactionsCubit>();
    final accountsCubit = context.read<AccountsCubit>();
    final dailyClosingCubit = context.read<DailyClosingCubit>();
    final reportsCubit = context.read<ReportsCubit>();

    await txCubit.submitRechargeAsset(
      shopAssetAccountId: _selectedTargetAccount!.id,
      amount: amount,
      paidFromDrawer: isFromDrawer,
      drawerAccountId: isFromDrawer ? _selectedDrawerAccount?.id : null,
      referenceNumber: referenceNumber.isEmpty ? null : referenceNumber,
      notes: notes.isEmpty ? null : notes,
    );

    if (!mounted) return;

    if (txCubit.state is TransactionsError) {
      final rawErr = (txCubit.state as TransactionsError).message;
      final formatted = ErrorFormatter.format(rawErr, isArabic);

      setState(() => _isSubmitting = false);

      AppDialog.show(
        context,
        title: isArabic ? 'تعذر شحن الحساب' : 'Asset Recharge Failed',
        content: formatted.message,
        icon: Icons.error_outline_rounded,
        isDestructive: true,
        confirmText: isArabic ? 'حسناً، فهمت' : 'Got it',
        cancelText: isArabic ? 'إغلاق' : 'Close',
        onConfirm: () {},
      );
    } else {
      // Success: Pop current input dialog and show clean outcome dialog
      Navigator.of(context).pop();

      SyncCoordinator.instance.syncAll(isSilent: true);
      accountsCubit.loadAccounts(isSilent: true);
      dailyClosingCubit.loadDailyClosingData();
      reportsCubit.loadReports();

      final outcomeMessage = isFromDrawer
          ? (isArabic
              ? 'تم شحن رصيد "$targetName" بمبلغ $amount ج.م بنجاح، وخصم المبلغ تلقائياً من نقدية الدرج الرئيسي.'
              : 'Recharged "$targetName" with $amount EGP (Deducted from main cash drawer).')
          : (isArabic
              ? 'تم شحن رصيد "$targetName" بمبلغ $amount ج.م بنجاح (شحن خارجي/بنكي - لم يُخصم من الدرج).'
              : 'Recharged "$targetName" with $amount EGP (External funding - drawer untouched).');

      AppDialog.show(
        context,
        title: isArabic ? 'تم شحن الحساب بنجاح' : 'Asset Recharged Successfully',
        content: outcomeMessage,
        icon: Icons.check_circle_outline_rounded,
        confirmText: isArabic ? 'ممتاز' : 'Awesome',
        cancelText: isArabic ? 'إغلاق' : 'Close',
        onConfirm: () {},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.iosSystemBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.bolt_rounded, color: AppColors.iosSystemBlue, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? 'شحن محفظة / مكنة فوري' : 'Recharge Wallet / POS Machine',
                            style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isArabic ? 'تغذية رصيد خطوط كاش أو مكن الخدمات' : 'Top up POS machine or wallet line balance',
                            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                BlocBuilder<AccountsCubit, AccountsState>(
                  builder: (context, state) {
                    List<Account> assetAccounts = [];
                    List<Account> drawerAccounts = [];
                    if (state is AccountsLoaded) {
                      assetAccounts = state.accounts
                          .where((a) => a.isEWallet || a.isFawryMachine || a.isPosMachine)
                          .toList();
                      drawerAccounts = state.accounts.where((a) => a.isCashDrawer).toList();
                      if (_selectedDrawerAccount == null && drawerAccounts.isNotEmpty) {
                        _selectedDrawerAccount = drawerAccounts.first;
                      }
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isArabic ? 'الحساب المراد شحنه' : 'Target Asset Account', style: AppTextStyles.labelMedium),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<Account>(
                          initialValue: _selectedTargetAccount,
                          isExpanded: true,
                          decoration: InputDecoration(
                            hintText: isArabic ? 'اختر مكنة فوري أو محفظة كاش' : 'Select POS or Wallet',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          items: assetAccounts.map((account) {
                            return DropdownMenuItem<Account>(
                              value: account,
                              child: Text(
                                '${account.name} (${account.currentBalance} EGP)',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedTargetAccount = val),
                        ),
                        const SizedBox(height: 16),
                        if (_isFromDrawer) ...[
                          Text(isArabic ? 'درج النقدية' : 'Cash Drawer', style: AppTextStyles.labelMedium),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<Account>(
                            initialValue: _selectedDrawerAccount,
                            isExpanded: true,
                            decoration: InputDecoration(
                              hintText: isArabic ? 'اختر الدرج' : 'Select drawer',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            ),
                            items: drawerAccounts.map((account) {
                              return DropdownMenuItem<Account>(
                                value: account,
                                child: Text(account.name, overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedDrawerAccount = val),
                          ),
                          const SizedBox(height: 16),
                        ],
                        RadioGroup<bool>(
                          groupValue: _isFromDrawer,
                          onChanged: (val) => setState(() => _isFromDrawer = val!),
                          child: Row(
                            children: [
                              Expanded(
                                child: RadioListTile<bool>(
                                  title: Text(isArabic ? 'من الدرج' : 'From Drawer', style: AppTextStyles.bodyMedium),
                                  value: true,
                                  groupValue: _isFromDrawer,
                                  onChanged: (val) => setState(() => _isFromDrawer = val!),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                              Expanded(
                                child: RadioListTile<bool>(
                                  title: Text(isArabic ? 'حساب خارجي' : 'External Bank', style: AppTextStyles.bodyMedium),
                                  value: false,
                                  groupValue: _isFromDrawer,
                                  onChanged: (val) => setState(() => _isFromDrawer = val!),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _amountController,
                  label: isArabic ? 'مبلغ الشحن (ج.م)' : 'Recharge Amount (EGP)',
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (val) {
                    if (val == null || val.isEmpty) return isArabic ? 'برجاء إدخال المبلغ' : 'Enter amount';
                    if ((double.tryParse(val) ?? 0) <= 0) return isArabic ? 'مبلغ غير صالح' : 'Invalid amount';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _referenceController,
                  label: isArabic ? 'رقم المرجع' : 'Reference Number',
                  hint: isArabic ? 'رقم إيصال المندوب أو التحويل' : 'Distributor receipt or transfer reference',
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _notesController,
                  label: isArabic ? 'ملاحظات' : 'Notes',
                  hint: isArabic ? 'مثال: شحن مكنة فوري رقم 1 من المندوب' : 'e.g. Fawry POS top-up via distributor...',
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: isArabic ? 'إلغاء' : 'Cancel',
                        isOutlined: true,
                        onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        text: isArabic ? 'تأكيد الشحن' : 'Confirm Recharge',
                        isLoading: _isSubmitting,
                        onPressed: _isSubmitting ? null : _submit,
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
}
