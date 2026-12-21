import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/authenticated_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../accounts/domain/entities/account.dart';
import '../cubit/accounts_cubit.dart';
import '../cubit/accounts_state.dart';

class AddCustomMachineDialog extends StatefulWidget {
  const AddCustomMachineDialog({super.key});

  static Future<Account?> show(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final isManager = authState is Authenticated &&
        (authState.user.role == UserRole.manager || authState.user.role == UserRole.superAdmin);

    if (!isManager) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('عذراً، إضافة الحسابات والماكينات متاحة للمدير فقط.'),
          backgroundColor: AppColors.error,
        ),
      );
      return Future.value(null);
    }

    return showDialog<Account>(
      context: context,
      builder: (_) => const AddCustomMachineDialog(),
    );
  }

  @override
  State<AddCustomMachineDialog> createState() => _AddCustomMachineDialogState();
}

class _AddCustomMachineDialogState extends State<AddCustomMachineDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController(text: '0.0');
  String _selectedType = 'Fawry';
  bool _isSubmitting = false;

  final List<Map<String, String>> _types = [
    {'value': 'Fawry', 'labelAr': 'ماكينة فوري (Fawry)', 'labelEn': 'Fawry POS Machine', 'provider': 'Fawry'},
    {'value': 'Aman', 'labelAr': 'ماكينة أمان (Aman)', 'labelEn': 'Aman POS Machine', 'provider': 'Aman'},
    {'value': 'Vodafone', 'labelAr': 'محفظة إلكترونية (فودافون/إتصالات/أورنج)', 'labelEn': 'Electronic Wallet', 'provider': 'Vodafone'},
    {'value': 'CashDrawer', 'labelAr': 'درج النقدية الرئيسي', 'labelEn': 'Main Cash Drawer', 'provider': 'Drawer'},
    {'value': 'Other', 'labelAr': 'حساب / ماكينة أخرى', 'labelEn': 'Other Asset / Account', 'provider': 'Other'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final balance = double.tryParse(_balanceController.text.trim()) ?? 0.0;
    final selectedTypeObj = _types.firstWhere((t) => t['value'] == _selectedType, orElse: () => _types.first);
    final provider = selectedTypeObj['provider'] ?? 'Other';

    setState(() => _isSubmitting = true);

    try {
      final cubit = context.read<AccountsCubit>();
      final newAccount = await cubit.createAccount(
        name: name,
        type: _selectedType,
        provider: provider,
        openingBalance: balance,
      );

      if (mounted) {
        if (newAccount != null) {
          Navigator.of(context).pop(newAccount);
        } else {
          final err = (cubit.state is AccountsError)
              ? (cubit.state as AccountsError).message
              : 'Failed to create machine';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(err), backgroundColor: AppColors.error),
          );
          setState(() => _isSubmitting = false);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.devices, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.addAccount,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.machineName,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                textDirection: TextDirection.ltr,
                textAlign: isArabic ? TextAlign.right : TextAlign.left,
                decoration: InputDecoration(
                  hintText: isArabic ? 'مثال: ماكينة فوري 1 / VF-Cash' : 'e.g. Fawry POS 1 / VF-Cash',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.requiredField;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                l10n.machineType,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                isExpanded: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                items: _types.map((type) {
                  return DropdownMenuItem<String>(
                    value: type['value'],
                    child: Text(
                      isArabic ? type['labelAr']! : type['labelEn']!,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedType = val);
                  }
                },
              ),
              const SizedBox(height: 16),
              Text(
                l10n.openingBalance,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _balanceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  suffixText: 'ج.م',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return l10n.requiredField;
                  }
                  if (double.tryParse(val) == null) {
                    return 'رقم غير صحيح';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(null),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : Text(l10n.saveMachine, style: const TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
