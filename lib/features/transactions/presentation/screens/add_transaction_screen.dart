import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/error_formatter.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/components/app_button.dart';
import '../../../../shared/components/app_dialog.dart';
import '../../../../shared/components/app_text_field.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../../accounts/presentation/cubit/accounts_cubit.dart';
import '../../../accounts/presentation/cubit/accounts_state.dart';
import '../../../daily_closing/presentation/cubit/daily_closing_cubit.dart';
import '../../../reports/presentation/cubit/reports_cubit.dart';
import '../../domain/entities/transaction_type.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';
import '../utils/transaction_type_label.dart';
import '../widgets/account_machine_dropdown_field.dart';
import '../widgets/drawer_income_dialog.dart';
import '../widgets/preset_amount_chips.dart';
import '../widgets/recharge_asset_dialog.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  TransactionType _selectedType = TransactionType.vodafoneWithdrawal;
  Account? _selectedDrawerAccount;
  Account? _selectedAssetAccount;
  bool _isSubmitting = false;

  final _grossAmountController = TextEditingController();
  final _commissionController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _referenceController = TextEditingController();
  final _employeeNameController = TextEditingController();
  final _notesController = TextEditingController();
  int _expenseCategory = 1;

  @override
  void initState() {
    super.initState();
    // Pre-transaction form sync: fetch active accounts silently in background
    context.read<AccountsCubit>().loadAccounts(isSilent: true);
  }

  @override
  void dispose() {
    _grossAmountController.dispose();
    _commissionController.dispose();
    _customerPhoneController.dispose();
    _customerNameController.dispose();
    _referenceController.dispose();
    _employeeNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedType.requiresAssetAccount && _selectedAssetAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.requiredField),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final gross = double.tryParse(_grossAmountController.text.trim()) ?? 0.0;
    final comm = double.tryParse(_commissionController.text.trim()) ?? 0.0;
    final net = _selectedType.calculateNet(gross: gross, commission: comm);

    setState(() => _isSubmitting = true);

    final txCubit = context.read<TransactionsCubit>();
    final accountsCubit = context.read<AccountsCubit>();
    final dailyClosingCubit = context.read<DailyClosingCubit>();
    final reportsCubit = context.read<ReportsCubit>();

    if (_selectedType == TransactionType.fawryCashOut) {
      await txCubit.submitFawryCashOut(
        fawryMachineAccountId: _selectedAssetAccount!.id,
        drawerAccountId: _selectedDrawerAccount!.id,
        grossAmount: gross,
        commissionAmount: comm,
        referenceTransactionNumber: _referenceController.text.trim().isNotEmpty
            ? _referenceController.text.trim()
            : null,
        customerName: _customerNameController.text.trim().isNotEmpty
            ? _customerNameController.text.trim()
            : null,
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
      );
    } else {
      await txCubit.submitTransaction(
        type: _selectedType,
        drawerAccountId: _selectedDrawerAccount?.id,
        shopAssetAccountId: _selectedAssetAccount?.id,
        grossAmount: gross,
        commissionAmount: comm,
        netAmount: net,
        customerPhoneNumber:
            (_selectedType.requiresCustomer &&
                _customerPhoneController.text.trim().isNotEmpty)
            ? _customerPhoneController.text.trim()
            : null,
        customerName:
            (_selectedType.requiresCustomer &&
                _customerNameController.text.trim().isNotEmpty)
            ? _customerNameController.text.trim()
            : null,
        referenceTransactionNumber: _referenceController.text.trim().isNotEmpty
            ? _referenceController.text.trim()
            : null,
        expenseCategory: _selectedType.requiresExpenseCategory
            ? _expenseCategory
            : null,
        employeeName: _selectedType.requiresEmployeeName
            ? _employeeNameController.text.trim()
            : null,
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
      );
    }

    if (mounted) {
      if (txCubit.state is TransactionsError) {
        final err = (txCubit.state as TransactionsError).message;
        final formatted = ErrorFormatter.format(err, isArabic);
        AppDialog.show(
          context,
          title: formatted.title,
          content: formatted.message,
          icon: Icons.warning_amber_rounded,
          isDestructive: true,
          confirmText: isArabic ? 'حسناً، فهمت' : 'Got it',
          cancelText: isArabic ? 'إغلاق' : 'Close',
          onConfirm: () {},
        );
        // On Insufficient balance / conflict error: immediately refresh accounts silently
        accountsCubit.loadAccounts(isSilent: true);
        setState(() => _isSubmitting = false);
      } else {
        // Instant post-mutation refresh across all core cubits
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
        return type == _selectedType
            ? localizedBillPaymentNameForAccount(
                assetAccount: _selectedAssetAccount,
                l10n: l10n,
                isArabic: isArabic,
              )
            : l10n.typeFawryBill;
      case TransactionType.fawryCashOut:
        return Localizations.localeOf(context).languageCode == 'ar'
            ? 'سحب بالفيزا (فوري)'
            : 'Fawry Card Cash-Out';
      case TransactionType.saleCash:
        return l10n.typeSaleCash;
      case TransactionType.expense:
        return l10n.typeExpense;
      case TransactionType.employeeAdvance:
        return l10n.typeEmployeeAdvance;
      case TransactionType.drawerIncome:
        return Localizations.localeOf(context).languageCode == 'ar'
            ? 'إيداع سيولة بالدرج'
            : 'Drawer Cash Injection';
      case TransactionType.rechargeAsset:
        return Localizations.localeOf(context).languageCode == 'ar'
            ? 'شحن محفظة / مكنة'
            : 'Recharge Wallet / POS';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final expenseCategories = [
      {'id': 1, 'label': l10n.categoryRent},
      {'id': 2, 'label': l10n.categoryElectricity},
      {'id': 3, 'label': l10n.categoryBuffet},
      {'id': 4, 'label': l10n.categoryMaintenance},
      {'id': 5, 'label': l10n.categoryOther},
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.newTransaction)),
      body: BlocBuilder<AccountsCubit, AccountsState>(
        builder: (context, accountsState) {
          List<Account> allAccounts = [];
          if (accountsState is AccountsLoaded) {
            allAccounts = accountsState.accounts
                .where((a) => a.isActive)
                .toList();
          }

          // Employee advances may be paid from any active account; other operations use drawers only.
          final drawerAccounts =
              _selectedType == TransactionType.employeeAdvance
              ? allAccounts
              : allAccounts.where((a) => a.isCashDrawer).toList();

          if (_selectedDrawerAccount != null &&
              drawerAccounts.any((a) => a.id == _selectedDrawerAccount!.id)) {
            _selectedDrawerAccount = drawerAccounts.firstWhere(
              (a) => a.id == _selectedDrawerAccount!.id,
            );
          } else if (drawerAccounts.isNotEmpty) {
            _selectedDrawerAccount = drawerAccounts.first;
          } else if (allAccounts.isNotEmpty) {
            _selectedDrawerAccount = allAccounts.first;
          }

          // 2. Asset / Machine / Wallet Accounts Filtered per Transaction Type
          List<Account> assetAccounts = [];
          if (_selectedType == TransactionType.vodafoneWithdrawal ||
              _selectedType == TransactionType.vodafoneTransferExtra) {
            // Electronic Wallets ONLY
            assetAccounts = allAccounts
                .where((a) => a.isEWallet && !a.isCashDrawer)
                .toList();
            if (assetAccounts.isEmpty) {
              assetAccounts = allAccounts
                  .where((a) => !a.isCashDrawer && !a.isFawryMachine)
                  .toList();
            }
          } else if (_selectedType == TransactionType.fawryBill ||
              _selectedType == TransactionType.fawryCashOut) {
            // Fawry / POS Machines ONLY
            assetAccounts = allAccounts
                .where((a) => a.isFawryMachine || a.isPosMachine)
                .toList();
            if (assetAccounts.isEmpty) {
              assetAccounts = allAccounts
                  .where((a) => !a.isCashDrawer)
                  .toList();
            }
          } else {
            assetAccounts = allAccounts.where((a) => !a.isCashDrawer).toList();
          }

          if (_selectedAssetAccount != null &&
              assetAccounts.any((a) => a.id == _selectedAssetAccount!.id)) {
            _selectedAssetAccount = assetAccounts.firstWhere(
              (a) => a.id == _selectedAssetAccount!.id,
            );
          } else if (assetAccounts.isNotEmpty) {
            _selectedAssetAccount = assetAccounts.first;
          } else {
            _selectedAssetAccount = null;
          }

          final gross =
              double.tryParse(_grossAmountController.text.trim()) ?? 0.0;
          final comm =
              double.tryParse(_commissionController.text.trim()) ?? 0.0;
          final calculatedNet = _selectedType.calculateNet(
            gross: gross,
            commission: comm,
          );

          // Custom Label Texts
          String drawerLabelText;
          if (_selectedType == TransactionType.vodafoneWithdrawal ||
              _selectedType == TransactionType.fawryCashOut) {
            drawerLabelText = isArabic
                ? '💵 درج النقدية (الذي يُصرف منه الكاش للعميل)'
                : '💵 Cash Drawer (Disbursing Cash)';
          } else if (_selectedType == TransactionType.vodafoneTransferExtra ||
              _selectedType == TransactionType.fawryBill) {
            drawerLabelText = isArabic
                ? '💵 درج النقدية (الذي يُستلم به كاش المعاملة)'
                : '💵 Cash Drawer (Receiving Cash)';
          } else {
            drawerLabelText = isArabic
                ? '💵 درج النقدية الرئيسي'
                : '💵 Main Cash Drawer';
          }
          if (_selectedType == TransactionType.employeeAdvance) {
            drawerLabelText = isArabic
                ? '💳 الحساب المصروف منه السلفة'
                : 'Account for Employee Advance';
          }

          String assetLabelText;
          if (_selectedType == TransactionType.vodafoneWithdrawal ||
              _selectedType == TransactionType.vodafoneTransferExtra) {
            assetLabelText = isArabic
                ? '📱 محفظة فودافون كاش / المحفظة الرقمية'
                : '📱 Vodafone Cash / Electronic Wallet';
          } else if (_selectedType == TransactionType.fawryBill ||
              _selectedType == TransactionType.fawryCashOut) {
            assetLabelText = isArabic
                ? '💳 ماكينة الدفع الإلكتروني / POS'
                : '💳 Electronic Payment / POS Machine';
          } else {
            assetLabelText = l10n.sourceAccount;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Special Operations Banner Shortcuts
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => DrawerIncomeDialog.show(context),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.success.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.arrow_downward_rounded,
                                  color: AppColors.success,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      isArabic
                                          ? 'إيداع بالدرج'
                                          : 'Drawer Income',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => RechargeAssetDialog.show(context),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.iosSystemBlue.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.iosSystemBlue.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.bolt_rounded,
                                  color: AppColors.iosSystemBlue,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      isArabic
                                          ? 'شحن مكنة/محفظة'
                                          : 'Recharge Asset',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.iosSystemBlue,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Text(l10n.operationType, style: AppTextStyles.titleMedium),
                  const SizedBox(height: 10),

                  // Transaction Type Choice Chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TransactionType.values
                        .where(
                          (t) =>
                              t != TransactionType.rechargeAsset &&
                              t != TransactionType.drawerIncome,
                        )
                        .map((t) {
                          final isSelected = _selectedType == t;
                          return ChoiceChip(
                            label: Text(
                              _getTypeLocalizedName(t, l10n, isArabic),
                            ),
                            selected: isSelected,
                            onSelected: _isSubmitting
                                ? null
                                : (_) {
                                    setState(() {
                                      _selectedType = t;
                                      _commissionController.clear();
                                      _selectedAssetAccount = null;
                                    });
                                  },
                            selectedColor: AppColors.secondary,
                            labelStyle: AppTextStyles.labelMedium.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            backgroundColor: AppColors.surfaceVariant,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          );
                        })
                        .toList(),
                  ),
                  const SizedBox(height: 24),

                  // Cash Drawer Dropdown Selector
                  AccountMachineDropdownField(
                    labelText: drawerLabelText,
                    accounts: drawerAccounts.isNotEmpty
                        ? drawerAccounts
                        : allAccounts,
                    selectedAccountId: _selectedDrawerAccount?.id,
                    onAccountSelected: (acc) =>
                        setState(() => _selectedDrawerAccount = acc),
                  ),
                  const SizedBox(height: 18),

                  // Shop Asset Machine / Wallet Dropdown Selector (if required)
                  if (_selectedType.requiresAssetAccount) ...[
                    AccountMachineDropdownField(
                      labelText: assetLabelText,
                      accounts: assetAccounts,
                      selectedAccountId: _selectedAssetAccount?.id,
                      onAccountSelected: (acc) =>
                          setState(() => _selectedAssetAccount = acc),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Gross Amount Input Field with Quick Presets
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedType == TransactionType.fawryCashOut
                            ? (isArabic
                                  ? 'مبلغ سحب الفيزا الكلي (Gross)'
                                  : 'Gross Visa Amount')
                            : l10n.grossAmount,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        l10n.quickPresets,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  PresetAmountChips(
                    onAmountSelected: (presetAmount) {
                      setState(() {
                        _grossAmountController.text = presetAmount
                            .toInt()
                            .toString();
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    label: '',
                    hint: '0.00',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    controller: _grossAmountController,
                    onChanged: (_) => setState(() {}),
                    validator: (val) =>
                        AppValidators.validateNumber(val, l10n.grossAmount),
                  ),
                  const SizedBox(height: 18),

                  // Commission Input (for relevant types)
                  if (_selectedType == TransactionType.vodafoneWithdrawal ||
                      _selectedType == TransactionType.vodafoneTransferExtra ||
                      _selectedType == TransactionType.fawryBill ||
                      _selectedType == TransactionType.fawryCashOut ||
                      _selectedType == TransactionType.saleCash) ...[
                    AppTextField(
                      label: l10n.commissionAmount,
                      hint: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      controller: _commissionController,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Customer Fields
                  if (_selectedType.requiresCustomer) ...[
                    AppTextField(
                      label: l10n.customerPhone,
                      hint: '010xxxxxxx',
                      keyboardType: TextInputType.phone,
                      controller: _customerPhoneController,
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: l10n.customerName,
                      hint: isArabic ? 'مثال: طارق عمر' : 'e.g. Tarek Omar',
                      controller: _customerNameController,
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: l10n.referenceNumber,
                      hint: 'e.g. FAWRY-CARD-987654',
                      controller: _referenceController,
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Expense Category Predefined Dropdown
                  if (_selectedType.requiresExpenseCategory) ...[
                    Text(
                      l10n.expenseCategory,
                      style: AppTextStyles.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      initialValue: _expenseCategory,
                      items: expenseCategories.map((cat) {
                        return DropdownMenuItem<int>(
                          value: cat['id'] as int,
                          child: Text(cat['label'] as String),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          setState(() => _expenseCategory = val ?? 1),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Employee Name
                  if (_selectedType.requiresEmployeeName) ...[
                    AppTextField(
                      label: l10n.employeeName,
                      hint: isArabic
                          ? 'مثال: الكاشير علي حسن'
                          : 'e.g. Cashier Ali Hassan',
                      controller: _employeeNameController,
                      validator: (val) => AppValidators.validateRequired(
                        val,
                        l10n.employeeName,
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Notes
                  AppTextField(
                    label: l10n.notes,
                    hint: isArabic
                        ? 'ملاحظات إضافية على المعاملة'
                        : 'Additional comments',
                    controller: _notesController,
                  ),
                  const SizedBox(height: 24),

                  // Financial Impact Preview Box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.calculate_outlined,
                              color: AppColors.secondary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isArabic
                                  ? 'معاينة الأثر المالي'
                                  : 'Financial Impact Preview',
                              style: AppTextStyles.titleMedium.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_selectedType == TransactionType.fawryCashOut) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '💳 ماكينة فوري (+ رصيد الفيزا المشحون)'
                                      : '💳 Fawry Machine (+ Card)',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '+${AppFormatters.formatCurrency(gross)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '💵 درج النقدية (- كاش مسلّم للعميل)'
                                      : '💵 Cash Drawer (- Outflow)',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '-${AppFormatters.formatCurrency(calculatedNet)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '📈 عمولة المحل (أرباح صافية)'
                                      : '📈 Net Shop Commission',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '+${AppFormatters.formatCurrency(comm)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ] else if (_selectedType ==
                            TransactionType.vodafoneWithdrawal) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '📱 محفظة فودافون كاش (+ رصيد مسحوب)'
                                      : '📱 Wallet (+ Inflow)',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '+${AppFormatters.formatCurrency(gross)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '💵 درج النقدية (- كاش مسلّم للعميل)'
                                      : '💵 Cash Drawer (- Outflow)',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '-${AppFormatters.formatCurrency(calculatedNet)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '📈 عمولة المحل (أرباح صافية)'
                                      : '📈 Net Shop Commission',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '+${AppFormatters.formatCurrency(comm)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ] else if (_selectedType ==
                            TransactionType.vodafoneTransferExtra) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '📱 محفظة فودافون كاش (- رصيد محول)'
                                      : '📱 Wallet (- Outflow)',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '-${AppFormatters.formatCurrency(gross)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '💵 درج النقدية (+ كاش مستلم من العميل)'
                                      : '💵 Cash Drawer (+ Inflow)',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '+${AppFormatters.formatCurrency(calculatedNet)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '📈 عمولة المحل (أرباح صافية)'
                                      : '📈 Net Shop Commission',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '+${AppFormatters.formatCurrency(comm)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ] else if (_selectedType ==
                            TransactionType.fawryBill) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '💳 ${_selectedAssetAccount?.name ?? 'الماكينة'} (- رصيد الفاتورة)'
                                      : '💳 ${_selectedAssetAccount?.name ?? 'Machine'} (- Bill Balance)',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.error,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '-${AppFormatters.formatCurrency(gross)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '💵 درج النقدية (+ كاش الفاتورة المستلم)'
                                      : '💵 Cash Drawer (+ Inflow)',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '+${AppFormatters.formatCurrency(calculatedNet)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  isArabic
                                      ? '📈 عمولة المحل (أرباح صافية)'
                                      : '📈 Net Shop Commission',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '+${AppFormatters.formatCurrency(comm)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.grossAmount,
                                style: AppTextStyles.labelMedium,
                              ),
                              Text(
                                AppFormatters.formatCurrency(gross),
                                style: AppTextStyles.bodyMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.commissionAmount,
                                style: AppTextStyles.labelMedium,
                              ),
                              Text(
                                AppFormatters.formatCurrency(comm),
                                style: AppTextStyles.bodyMedium,
                              ),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.netAmount,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                AppFormatters.formatCurrency(calculatedNet),
                                style: AppTextStyles.titleMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  AppButton(
                    text: l10n.submitTransaction,
                    isLoading: _isSubmitting,
                    onPressed: _isSubmitting ? null : _submit,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
