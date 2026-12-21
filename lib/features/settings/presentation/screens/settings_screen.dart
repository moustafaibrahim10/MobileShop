import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/routes.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/app_dialog.dart';
import '../../../auth/domain/entities/authenticated_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isPurging = false;

  Future<void> _openWhatsApp() async {
    final Uri whatsappAppUri = Uri.parse('whatsapp://send?phone=201030340504');
    final Uri whatsappApiUri = Uri.parse('https://api.whatsapp.com/send?phone=201030340504');
    final Uri whatsappWebUri = Uri.parse('https://wa.me/201030340504');

    try {
      if (await canLaunchUrl(whatsappAppUri)) {
        await launchUrl(whatsappAppUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(whatsappApiUri)) {
        await launchUrl(whatsappApiUri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(whatsappWebUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      await launchUrl(whatsappApiUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _handlePurgeData(BuildContext context, bool isArabic) async {
    AppDialog.show(
      context,
      title: isArabic ? 'تنظيف البيانات القديمة' : 'Purge Old Data',
      content: isArabic
          ? 'هل أنت متأكد من مسح البيانات والمعاملات القديمة التي مضى عليها أكثر من 30 يوماً؟ لا يمكن التراجع عن هذه العملية.'
          : 'Are you sure you want to purge data older than 30 days? This action cannot be undone.',
      confirmText: isArabic ? 'مسح البيانات' : 'Purge Data',
      cancelText: isArabic ? 'إلغاء' : 'Cancel',
      isDestructive: true,
      icon: Icons.delete_sweep_rounded,
      onConfirm: () async {
        final messenger = ScaffoldMessenger.of(context);
        setState(() => _isPurging = true);
        try {
          final dio = sl<Dio>();
          await dio.post(
            ApiConstants.purgeData,
            queryParameters: const {'retentionDays': 30},
            options: Options(headers: {
              'X-Maintenance-Secret': ApiConstants.maintenanceSecret,
            }),
          );

          if (mounted) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(isArabic ? 'تم مسح البيانات القديمة بنجاح' : 'Old data purged successfully'),
                backgroundColor: AppColors.secondary,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
            SyncCoordinator.instance.syncAll(isSilent: true);
          }
        } catch (e) {
          if (mounted) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(isArabic ? 'حدث خطأ أثناء مسح البيانات' : 'Error purging data: $e'),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
        } finally {
          if (mounted) {
            setState(() => _isPurging = false);
          }
        }
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabSettings),
      ),
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is Unauthenticated) {
            Navigator.pushNamedAndRemoveUntil(context, Routes.login, (route) => false);
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(isArabic ? 'الملف الشخصي والصلاحية' : 'Profile & Role', style: AppTextStyles.titleMedium),
            const SizedBox(height: 12),
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                String name = 'User Account';
                String shop = 'Store';
                UserRole role = UserRole.manager;

                if (state is Authenticated) {
                  name = state.user.username;
                  shop = state.user.shopName;
                  role = state.user.role;
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      tileColor: AppColors.surface,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person_rounded, color: AppColors.primary),
                      ),
                      title: Text(name, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                      subtitle: Text('$shop • ${role.displayName}', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                    ),
                    const SizedBox(height: 24),

                    // Employee Management Section (Manager / SuperAdmin Only)
                    if (role == UserRole.manager || role == UserRole.superAdmin) ...[
                      Text(isArabic ? 'إدارة الكاشيرات والموظفين' : 'Cashiers & Staff Management', style: AppTextStyles.titleMedium),
                      const SizedBox(height: 12),
                      ListTile(
                        onTap: () => Navigator.pushNamed(context, Routes.users),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        tileColor: AppColors.surface,
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.people_alt_rounded, color: AppColors.secondary),
                        ),
                        title: Text(
                          isArabic ? 'إدارة الكاشيرات والموظفين' : 'Manage Cashiers & Staff',
                          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          isArabic ? 'عرض، بحث وإضافة كاشير أو مدير محل' : 'View, search, and add shop cashiers or managers',
                          style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // System Maintenance & Data Purging (Manager / Admin Only)
                    if (role == UserRole.superAdmin) ...[
                      Text(isArabic ? 'صيانة النظام والبيانات' : 'System & Data Maintenance', style: AppTextStyles.titleMedium),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
                        ),
                        child: ListTile(
                          onTap: _isPurging ? null : () => _handlePurgeData(context, isArabic),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          tileColor: AppColors.surface,
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: _isPurging
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CupertinoActivityIndicator(),
                                  )
                                : const Icon(Icons.delete_sweep_rounded, color: AppColors.warning),
                          ),
                          title: Text(
                            isArabic ? 'مسح البيانات القديمة (أكثر من 30 يوم)' : 'Purge Old Data (> 30 Days)',
                            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            isArabic ? 'حذف المعاملات والتقارير القديمة لتخفيف المساحة' : 'Remove transactions older than 30 days',
                            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.warning),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ],
                );
              },
            ),

            Text(isArabic ? 'تفضيلات التطبيق' : 'App Preferences', style: AppTextStyles.titleMedium),
            const SizedBox(height: 12),

            // Language Selection Card
            BlocBuilder<LocaleCubit, Locale>(
              builder: (context, currentLocale) {
                final isAr = currentLocale.languageCode == 'ar';
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border, width: 0.6),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x06000000),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.iosSystemBlue.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(CupertinoIcons.globe, color: AppColors.iosSystemBlue, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.appLanguage,
                                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isAr ? l10n.arabic : l10n.english,
                                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoSlidingSegmentedControl<String>(
                          groupValue: currentLocale.languageCode,
                          backgroundColor: AppColors.surfaceVariant,
                          thumbColor: AppColors.surface,
                          padding: const EdgeInsets.all(4),
                          children: const {
                            'ar': Padding(
                              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                              child: Text(
                                'العربية 🇪🇬',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            'en': Padding(
                              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                              child: Text(
                                'English 🇺🇸',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          },
                          onValueChanged: (val) {
                            if (val != null) {
                              HapticFeedback.selectionClick();
                              context.read<LocaleCubit>().setLocale(Locale(val));
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(isArabic ? 'الدعم الفني والتطوير' : 'Developer & Support', style: AppTextStyles.titleMedium),
            const SizedBox(height: 12),

            // WhatsApp Contact Tile
            ListTile(
              onTap: _openWhatsApp,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: const Color(0xFF25D366).withValues(alpha: 0.4)),
              ),
              tileColor: AppColors.surface,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0x1F25D366),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chat_rounded, color: Color(0xFF25D366)),
              ),
              title: Text(
                isArabic ? 'الدعم الفني عبر الواتساب' : 'Technical Support on WhatsApp',
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                isArabic ? 'مصطفى إبراهيم • +201030340504' : 'Mostafa Ibrahim • +201030340504',
                style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
              ),
              trailing: const Icon(Icons.open_in_new_rounded, size: 20, color: Color(0xFF25D366)),
            ),
            const SizedBox(height: 36),

            // Logout Button
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
              ),
              child: ListTile(
                onTap: () {
                  AppDialog.show(
                    context,
                    title: isArabic ? 'تأكيد تسجيل الخروج' : 'Confirm Logout',
                    content: isArabic
                        ? 'هل أنت متأكد من رغبتك في تسجيل الخروج من التطبيق؟'
                        : 'Are you sure you want to sign out of your account?',
                    confirmText: isArabic ? 'تسجيل الخروج' : 'Log Out',
                    cancelText: isArabic ? 'إلغاء' : 'Cancel',
                    isDestructive: true,
                    icon: Icons.logout_rounded,
                    onConfirm: () {
                      context.read<AuthCubit>().logout();
                    },
                  );
                },
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                tileColor: AppColors.errorBg,
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.logout_rounded, color: AppColors.error),
                ),
                title: Text(
                  isArabic ? 'تسجيل الخروج' : 'Log Out',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  isArabic ? 'إنهاء الجلسة الحالية' : 'Sign out of current user session',
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.error.withValues(alpha: 0.8)),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.error),
              ),
            ),
            const SizedBox(height: 36),

            // Bottom Branding Footer
            Center(
              child: InkWell(
                onTap: _openWhatsApp,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      Text(
                        'Made by Mostafa Ibrahim',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '+201030340504',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: const Color(0xFF25D366),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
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
      ),
    );
  }
}
