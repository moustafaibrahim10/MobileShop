import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../auth/domain/entities/authenticated_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../../accounts/presentation/widgets/add_custom_machine_dialog.dart';

class AccountMachineDropdownField extends StatelessWidget {
  final List<Account> accounts;
  final String? selectedAccountId;
  final ValueChanged<Account> onAccountSelected;
  final String labelText;
  final String? hintText;
  final String? Function(String?)? validator;

  const AccountMachineDropdownField({
    super.key,
    required this.accounts,
    required this.selectedAccountId,
    required this.onAccountSelected,
    required this.labelText,
    this.hintText,
    this.validator,
  });

  static const String _addNewKey = '__ADD_NEW_MACHINE_ACTION__';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = context.watch<AuthCubit>().state;
    final isManager = authState is Authenticated &&
        (authState.user.role == UserRole.manager || authState.user.role == UserRole.superAdmin);

    final effectiveValue = (selectedAccountId != null && accounts.any((a) => a.id == selectedAccountId))
        ? selectedAccountId
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey(effectiveValue),
          initialValue: effectiveValue,
          isExpanded: true,
          icon: const Icon(CupertinoIcons.chevron_down, size: 16, color: AppColors.textSecondary),
          dropdownColor: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          decoration: InputDecoration(
            hintText: hintText ?? l10n.sourceAccount,
            filled: true,
            fillColor: AppColors.surfaceVariant,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border, width: 0.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border, width: 0.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.secondary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          items: [
            ...accounts.map((acc) {
              return DropdownMenuItem<String>(
                value: acc.id,
                child: Row(
                  children: [
                    Icon(
                      acc.isCashDrawer ? CupertinoIcons.money_dollar_circle_fill : CupertinoIcons.device_phone_portrait,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        acc.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                      ),
                    ),
                    Text(
                      '${acc.currentBalance.toStringAsFixed(0)} ج.م',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              );
            }),
            if (isManager)
              DropdownMenuItem<String>(
                value: _addNewKey,
                child: Row(
                  children: [
                    const Icon(CupertinoIcons.add_circled_solid, color: AppColors.iosSystemBlue, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      l10n.quickAddNewMachine,
                      style: const TextStyle(
                        color: AppColors.iosSystemBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: (val) async {
            if (val == _addNewKey) {
              final createdAccount = await AddCustomMachineDialog.show(context);
              if (createdAccount != null && context.mounted) {
                onAccountSelected(createdAccount);
              }
            } else if (val != null) {
              final acc = accounts.firstWhere((a) => a.id == val);
              onAccountSelected(acc);
            }
          },
          validator: validator ??
              (val) {
                if (val == null || val.isEmpty || val == _addNewKey) {
                  return l10n.requiredField;
                }
                return null;
              },
        ),
      ],
    );
  }
}
