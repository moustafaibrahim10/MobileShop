import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';

class PresetAmountChips extends StatelessWidget {
  final ValueChanged<double> onAmountSelected;
  final List<double> presets;

  const PresetAmountChips({
    super.key,
    required this.onAmountSelected,
    this.presets = const [50.0, 100.0, 200.0, 500.0, 1000.0],
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: presets.map((amount) {
          return Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: _PresetChipItem(
              amount: amount,
              onTap: () => onAmountSelected(amount),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PresetChipItem extends StatefulWidget {
  final double amount;
  final VoidCallback onTap;

  const _PresetChipItem({
    required this.amount,
    required this.onTap,
  });

  @override
  State<_PresetChipItem> createState() => _PresetChipItemState();
}

class _PresetChipItemState extends State<_PresetChipItem> {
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
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.18), width: 0.6),
          ),
          child: Text(
            '${widget.amount.toInt()} ج.م',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
