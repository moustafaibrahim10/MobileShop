import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/components/app_dialog.dart';
import '../../../../shared/components/app_text_field.dart';
import '../../data/models/user_model.dart';
import '../cubit/users_cubit.dart';
import '../cubit/users_state.dart';
import '../widgets/create_employee_dialog.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<UsersCubit>().loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showUserDetailsBottomSheet(BuildContext mainContext, String userId, bool isArabic) {
    final usersCubit = mainContext.read<UsersCubit>();
    final userDetailsFuture = usersCubit.getUserDetails(userId);

    showModalBottomSheet(
      context: mainContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: FutureBuilder<UserModel?>(
            future: userDetailsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 200,
                  child: Center(child: CupertinoActivityIndicator()),
                );
              }
              final user = snapshot.data;
              if (user == null) {
                return SizedBox(
                  height: 180,
                  child: Center(
                    child: Text(
                      isArabic ? 'فشل تحميل بيانات الموظف' : 'Failed to load employee details',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                );
              }

              final isApproved = user.status.toLowerCase() == 'approved';
              final isPending = user.status.toLowerCase() == 'pending';
              final statusColor = isApproved
                  ? AppColors.success
                  : (isPending ? AppColors.warning : AppColors.error);

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 5,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.fullName,
                              style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '@${user.username}',
                              style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 0.6),
                        ),
                        child: Text(
                          user.status,
                          style: AppTextStyles.labelSmall.copyWith(color: statusColor, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  _buildDetailRow(isArabic ? 'معرف الموظف (ID)' : 'User ID', user.id),
                  const SizedBox(height: 12),
                  _buildDetailRow(isArabic ? 'اسم المستخدم' : 'Username', user.username),
                  const SizedBox(height: 12),
                  _buildDetailRow(isArabic ? 'الاسم بالكامل' : 'Full Name', user.fullName),
                  const SizedBox(height: 12),
                  _buildDetailRow(isArabic ? 'الصلاحية / الدور' : 'Role', user.role),
                  const SizedBox(height: 12),
                  _buildDetailRow(isArabic ? 'الحالة' : 'Status', user.status),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    isArabic ? 'حالة التفعيل' : 'Active State',
                    user.isActive ? (isArabic ? 'نشط' : 'Active') : (isArabic ? 'غير نشط' : 'Inactive'),
                  ),
                  if (user.shopId != null && user.shopId!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildDetailRow(isArabic ? 'معرف المحل (Shop ID)' : 'Shop ID', user.shopId!),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(modalContext);
                        _confirmDeleteUser(mainContext, user.id, user.fullName, isArabic);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.errorBg,
                        foregroundColor: AppColors.error,
                        elevation: 0,
                        side: const BorderSide(color: AppColors.error, width: 0.8),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.delete_forever_rounded, color: AppColors.error),
                      label: Text(
                        isArabic ? 'حذف حساب الكاشير نهائياً' : 'Delete Cashier Account',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _confirmDeleteUser(BuildContext context, String userId, String fullName, bool isArabic) {
    final usersCubit = context.read<UsersCubit>();
    AppDialog.show(
      context,
      title: isArabic ? 'تأكيد حذف حساب الكاشير' : 'Confirm Delete Account',
      content: isArabic
          ? 'هل أنت متأكد من حذف حساب الكاشير "$fullName" نهائياً؟ لا يمكن التراجع عن هذا الإجراء.'
          : 'Are you sure you want to permanently delete cashier account "$fullName"? This action cannot be undone.',
      icon: Icons.delete_forever_rounded,
      isDestructive: true,
      confirmText: isArabic ? 'حذف الحساب' : 'Delete',
      cancelText: isArabic ? 'إلغاء' : 'Cancel',
      onConfirm: () => usersCubit.deleteUser(userId),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabic ? 'إدارة الكاشيرات والموظفين' : 'Cashiers & Staff',
          style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: isArabic ? 'تحديث' : 'Refresh',
            onPressed: () => context.read<UsersCubit>().loadUsers(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => CreateEmployeeDialog.show(context),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        label: Text(
          isArabic ? 'إضافة موظف' : 'Add Staff',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
            children: [
              AppTextField(
                label: '',
                hint: isArabic
                    ? 'بحث باسم الكاشير أو اسم المستخدم...'
                    : 'Search staff by name or username...',
                prefixIcon: const Icon(CupertinoIcons.search, size: 18, color: AppColors.textSecondary),
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<UsersCubit, UsersState>(
                  builder: (context, state) {
                    if (state is UsersLoading) {
                      return const Center(child: CupertinoActivityIndicator());
                    } else if (state is UsersError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
                            const SizedBox(height: 12),
                            Text(state.message, style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => context.read<UsersCubit>().loadUsers(),
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
                            ),
                          ],
                        ),
                      );
                    } else if (state is UsersLoaded) {
                      if (state.users.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.people_outline_rounded, size: 56, color: AppColors.textMuted),
                              const SizedBox(height: 12),
                              Text(
                                isArabic ? 'لا يوجد موظفين مسجلين حالياً' : 'No registered staff members yet',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        );
                      }

                      final filteredUsers = state.users.where((user) {
                        if (_searchQuery.isEmpty) return true;
                        return user.fullName.toLowerCase().contains(_searchQuery) ||
                            user.username.toLowerCase().contains(_searchQuery) ||
                            user.role.toLowerCase().contains(_searchQuery) ||
                            user.status.toLowerCase().contains(_searchQuery);
                      }).toList();

                      if (filteredUsers.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(CupertinoIcons.search, size: 48, color: AppColors.textMuted),
                              const SizedBox(height: 12),
                              Text(
                                isArabic ? 'لا توجد نتائج مطابقة للبحث' : 'No matching staff found',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () => context.read<UsersCubit>().loadUsers(),
                        child: ListView.builder(
                          itemCount: filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = filteredUsers[index];
                            final isApproved = user.status.toLowerCase() == 'approved';
                            final isPending = user.status.toLowerCase() == 'pending';
                            final statusColor = isApproved
                                ? AppColors.success
                                : (isPending ? AppColors.warning : AppColors.error);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: const BorderSide(color: AppColors.border, width: 0.6),
                              ),
                              elevation: 0,
                              color: AppColors.surface,
                              child: ListTile(
                                onTap: () => _showUserDetailsBottomSheet(context, user.id, isArabic),
                                leading: Stack(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(alpha: 0.12),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        user.role.toLowerCase() == 'cashier'
                                            ? Icons.point_of_sale_rounded
                                            : Icons.person_rounded,
                                        color: statusColor,
                                        size: 22,
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: user.isActive ? AppColors.success : AppColors.textMuted,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: AppColors.surface, width: 1.5),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                title: Text(
                                  user.fullName,
                                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  '@${user.username} • ${user.role}',
                                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: statusColor.withValues(alpha: 0.25), width: 0.6),
                                  ),
                                  child: Text(
                                    user.status,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
    );
  }
}
