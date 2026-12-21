import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/error_formatter.dart';
import '../../../../shared/components/app_dialog.dart';
import '../../../../shared/components/app_empty_view.dart';
import '../../../../shared/components/app_error_view.dart';
import '../../../../shared/components/app_loading.dart';
import '../../../auth/domain/entities/authenticated_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../cubit/accounts_cubit.dart';
import '../cubit/accounts_state.dart';
import '../widgets/account_card.dart';
import '../widgets/add_custom_machine_dialog.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<AccountsCubit>();
    if (cubit.state is AccountsInitial) {
      cubit.loadAccounts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = context.watch<AuthCubit>().state;
    final isManager = authState is Authenticated &&
        (authState.user.role == UserRole.manager || authState.user.role == UserRole.superAdmin);
    final isCashier = !isManager;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.liveAccounts),
      ),
      floatingActionButton: isManager
          ? Padding(
              padding: const EdgeInsets.only(bottom: 80.0),
              child: FloatingActionButton.extended(
                heroTag: 'accounts_fab',
                onPressed: () => AddCustomMachineDialog.show(context),
                backgroundColor: AppColors.secondary,
                icon: const Icon(Icons.add, color: Colors.white),
                label: Text(l10n.addAccount, style: const TextStyle(color: Colors.white)),
              ),
            )
          : null,
      body: BlocConsumer<AccountsCubit, AccountsState>(
        listener: (context, state) {
          final isArabic = Localizations.localeOf(context).languageCode == 'ar';
          if (state is AccountOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(child: Text(state.message, style: const TextStyle(fontWeight: FontWeight.bold))),
                  ],
                ),
                backgroundColor: AppColors.secondary,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            );
          } else if (state is AccountsActionError) {
            final formatted = ErrorFormatter.format(state.errorMessage, isArabic);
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
          } else if (state is AccountsError) {
            final formatted = ErrorFormatter.format(state.message, isArabic);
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
          }
        },
        builder: (context, state) {
          if (state is AccountsInitial || state is AccountsLoading) {
            return const AppLoading();
          } else if (state is AccountsError && state is! AccountsLoaded) {
            return AppErrorView(
              message: state.message,
              onRetry: () => context.read<AccountsCubit>().loadAccounts(),
            );
          } else if (state is AccountsLoaded) {
            if (state.accounts.isEmpty) {
              return AppEmptyView(
                title: l10n.noAccounts,
                message: isCashier ? '' : l10n.addAccount,
              );
            }
            final isArabic = Localizations.localeOf(context).languageCode == 'ar';
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
              itemCount: state.accounts.length,
              itemBuilder: (context, index) {
                final account = state.accounts[index];
                return AccountCard(
                  account: account,
                  isCashier: isCashier,
                  onDecommission: isManager
                      ? () => _confirmDecommissionAccount(context, account.id, account.name, isArabic)
                      : null,
                );
              },
            );
          }
          return const AppLoading();
        },
      ),
    );
  }

  void _confirmDecommissionAccount(BuildContext context, String accountId, String accountName, bool isArabic) {
    final accountsCubit = context.read<AccountsCubit>();
    AppDialog.show(
      context,
      title: isArabic ? 'تأكيد حذف الحساب' : 'Delete Account',
      content: isArabic
          ? 'هل أنت متأكد من حذف الحساب المالي "$accountName" نهائياً؟ لا يمكن التراجع عن هذا الإجراء.'
          : 'Are you sure you want to permanently delete account "$accountName"? This action cannot be undone.',
      icon: Icons.delete_forever_rounded,
      isDestructive: true,
      confirmText: isArabic ? 'حذف الحساب' : 'Delete',
      cancelText: isArabic ? 'إلغاء' : 'Cancel',
      onConfirm: () => accountsCubit.decommissionAccount(accountId),
    );
  }
}
