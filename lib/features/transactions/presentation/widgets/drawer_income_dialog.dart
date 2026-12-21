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

class DrawerIncomeDialog extends StatefulWidget {
  const DrawerIncomeDialog({super.key});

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
        child: const DrawerIncomeDialog(),
      ),
    );
  }

  @override
  State<DrawerIncomeDialog> createState() => _DrawerIncomeDialogState();
}

class _DrawerIncomeDialogState extends State<DrawerIncomeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  Account? _selectedDrawerAccount;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    if (_selectedDrawerAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabic ? 'برجاء اختيار الدرج المكتبي للإيداع' : 'Select drawer account')),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final notes = _notesController.text.trim();

    setState(() => _isSubmitting = true);

    final txCubit = context.read<TransactionsCubit>();
    final accountsCubit = context.read<AccountsCubit>();
    final dailyClosingCubit = context.read<DailyClosingCubit>();
    final reportsCubit = context.read<ReportsCubit>();

    await txCubit.submitDrawerIncome(
      drawerAccountId: _selectedDrawerAccount!.id,
      amount: amount,
      notes: notes.isEmpty ? null : notes,
    );

    if (!mounted) return;

    if (txCubit.state is TransactionsError) {
      final rawErr = (txCubit.state as TransactionsError).message;
      final formatted = ErrorFormatter.format(rawErr, isArabic);

      setState(() => _isSubmitting = false);

      AppDialog.show(
        context,
        title: isArabic ? 'تعذر الإيداع بالدرج' : 'Drawer Deposit Failed',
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

      AppDialog.show(
        context,
        title: isArabic ? 'تم الإيداع بالدرج بنجاح' : 'Drawer Deposit Successful',
        content: isArabic
            ? 'تم إيداع مبلغ $amount ج.م بنجاح في "${_selectedDrawerAccount?.name}"، وتم تحديث الأرصدة والتقارير الحية.'
            : 'Amount of $amount EGP has been successfully deposited into ${_selectedDrawerAccount?.name}.',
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
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.arrow_downward_rounded, color: AppColors.success, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? 'إيداع سيولة بالدرج' : 'Drawer Cash Injection',
                            style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isArabic ? 'إضافة رأس مال خارجي أو تحصيل ديون' : 'Add external cash directly into main drawer',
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
                    List<Account> drawerAccounts = [];
                    if (state is AccountsLoaded) {
                      drawerAccounts = state.accounts.where((a) => a.isCashDrawer).toList();
                      if (drawerAccounts.isEmpty) {
                        drawerAccounts = state.accounts;
                      }
                      if (_selectedDrawerAccount == null && drawerAccounts.isNotEmpty) {
                        _selectedDrawerAccount = drawerAccounts.first;
                      }
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isArabic ? 'الدرج المستهدف للإيداع' : 'Target Cash Drawer', style: AppTextStyles.labelMedium),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<Account>(
                          initialValue: _selectedDrawerAccount,
                          isExpanded: true,
                          decoration: InputDecoration(
                            hintText: isArabic ? 'اختر درج النقدية' : 'Select Cash Drawer',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          items: drawerAccounts.map((account) {
                            return DropdownMenuItem<Account>(
                              value: account,
                              child: Text(
                                '${account.name} (${account.currentBalance} EGP)',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedDrawerAccount = val),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _amountController,
                  label: isArabic ? 'المبلغ المودع (ج.م)' : 'Amount (EGP)',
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
                  controller: _notesController,
                  label: isArabic ? 'ملاحظات / بيان الإيداع' : 'Notes / Description',
                  hint: isArabic ? 'مثال: تغذية رأس مال، رد سلفة...' : 'e.g. Owner capital injection...',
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
                        text: isArabic ? 'تأكيد الإيداع' : 'Confirm Injection',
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
