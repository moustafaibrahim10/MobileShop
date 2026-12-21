import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AccountTypeSelector extends StatelessWidget {
  final String selectedType;
  final ValueChanged<String> onSelected;

  const AccountTypeSelector({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  static const List<Map<String, String>> accountTypes = [
    {'value': 'CashDrawer', 'label': 'Cash Drawer'},
    {'value': 'VodafoneWallet', 'label': 'Vodafone Wallet'},
    {'value': 'FawryMachine', 'label': 'Fawry Machine'},
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: accountTypes.map((item) {
        final value = item['value']!;
        final label = item['label']!;
        final isSelected = selectedType == value;
        return ChoiceChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (_) => onSelected(value),
          selectedColor: AppColors.secondary,
          labelStyle: AppTextStyles.labelMedium.copyWith(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          backgroundColor: AppColors.surfaceVariant,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        );
      }).toList(),
    );
  }
}
