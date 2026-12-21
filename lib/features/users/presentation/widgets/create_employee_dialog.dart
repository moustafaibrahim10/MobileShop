import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/components/app_button.dart';
import '../../../../shared/components/app_text_field.dart';
import '../cubit/users_cubit.dart';
import '../cubit/users_state.dart';

class CreateEmployeeDialog extends StatefulWidget {
  const CreateEmployeeDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => BlocProvider.value(
        value: context.read<UsersCubit>(),
        child: const CreateEmployeeDialog(),
      ),
    );
  }

  @override
  State<CreateEmployeeDialog> createState() => _CreateEmployeeDialogState();
}

class _CreateEmployeeDialogState extends State<CreateEmployeeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullNameController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      context.read<UsersCubit>().createEmployee(
            username: _usernameController.text.trim(),
            password: _passwordController.text.trim(),
            fullName: _fullNameController.text.trim(),
            role: 'Cashier',
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return BlocListener<UsersCubit, UsersState>(
      listener: (context, state) {
        if (state is UserCreatedSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.secondary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
          Navigator.pop(context);
        } else if (state is UsersError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: AppColors.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Centered Circular Header Icon
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.point_of_sale_rounded,
                      color: AppColors.secondary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Centered Dialog Title
                  Text(
                    isArabic ? 'إضافة كاشير جديد' : 'Add New Cashier',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Centered Subtitle
                  Text(
                    isArabic
                        ? 'أدخل بيانات حساب الكاشير الجديد'
                        : 'Enter new cashier account details',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, thickness: 0.7),
                  const SizedBox(height: 18),

                  // Full Name Field
                  AppTextField(
                    label: isArabic ? 'الاسم بالكامل' : 'Full Name',
                    hint: isArabic ? 'مثال: علي حسن' : 'e.g. Ali Hassan',
                    prefixIcon: const Icon(Icons.person_outline_rounded, size: 20, color: AppColors.textSecondary),
                    controller: _fullNameController,
                    validator: (val) =>
                        AppValidators.validateRequired(val, isArabic ? 'الاسم بالكامل' : 'Full Name'),
                  ),
                  const SizedBox(height: 14),

                  // Username Field
                  AppTextField(
                    label: isArabic ? 'اسم المستخدم' : 'Username',
                    hint: 'cashier_ali',
                    prefixIcon: const Icon(Icons.alternate_email_rounded, size: 20, color: AppColors.textSecondary),
                    controller: _usernameController,
                    validator: (val) =>
                        AppValidators.validateRequired(val, isArabic ? 'اسم المستخدم' : 'Username'),
                  ),
                  const SizedBox(height: 14),

                  // Password Field with Eye Toggle
                  AppTextField(
                    label: isArabic ? 'كلمة السر' : 'Password',
                    hint: '••••••••',
                    obscureText: _obscurePassword,
                    prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: AppColors.textSecondary),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    controller: _passwordController,
                    validator: (val) =>
                        AppValidators.validateRequired(val, isArabic ? 'كلمة السر' : 'Password'),
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons in Single Line
                  BlocBuilder<UsersCubit, UsersState>(
                    builder: (context, state) {
                      final isLoading = state is UsersLoading;
                      return Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text: l10n.cancel,
                              isOutlined: true,
                              onPressed: isLoading ? null : () => Navigator.pop(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppButton(
                              text: isArabic ? 'إضافة كاشير' : 'Add Cashier',
                              isLoading: isLoading,
                              onPressed: isLoading ? null : _submit,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
