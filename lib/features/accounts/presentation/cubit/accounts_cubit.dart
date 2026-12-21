import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/account.dart';
import '../../domain/usecases/add_account.dart';
import '../../domain/usecases/deactivate_account.dart';
import '../../domain/usecases/delete_account.dart';
import '../../domain/usecases/get_accounts.dart';
import '../../domain/usecases/update_account.dart';
import 'accounts_state.dart';

class AccountsCubit extends Cubit<AccountsState> {
  final GetAccounts getAccounts;
  final AddAccount addAccount;
  final UpdateAccount updateAccount;
  final DeactivateAccount deactivateAccount;
  final DeleteAccount deleteAccount;

  List<Account> _currentAccounts = [];

  AccountsCubit({
    required this.getAccounts,
    required this.addAccount,
    required this.updateAccount,
    required this.deactivateAccount,
    required this.deleteAccount,
  }) : super(AccountsInitial());

  Future<void> loadAccounts({bool isSilent = false}) async {
    if (!isSilent && state is! AccountsLoaded && state is! AccountsEmpty) {
      emit(AccountsLoading());
    }
    try {
      final accounts = await getAccounts();
      _currentAccounts = accounts;
      if (accounts.isEmpty) {
        emit(AccountsEmpty());
      } else {
        emit(AccountsLoaded(accounts));
      }
    } catch (e) {
      if (!isSilent) {
        final msg = e is Failure ? e.message : e.toString();
        emit(AccountsError(msg));
      }
    }
  }

  Future<Account?> createAccount({
    required String name,
    required String type,
    String? provider,
    required double openingBalance,
  }) async {
    try {
      final account = await addAccount(
        name: name,
        type: type,
        provider: provider,
        openingBalance: openingBalance,
      );
      emit(const AccountOperationSuccess('Account created successfully'));
      await loadAccounts();
      return account;
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      if (_currentAccounts.isNotEmpty) {
        emit(AccountsActionError(errorMessage: msg, accounts: _currentAccounts));
      } else {
        emit(AccountsError(msg));
      }
      return null;
    }
  }

  Future<void> toggleAccountStatus(String accountId, bool currentStatus) async {
    try {
      await updateAccount(accountId: accountId, isActive: !currentStatus);
      emit(AccountOperationSuccess(!currentStatus ? 'Account activated' : 'Account deactivated'));
      await loadAccounts();
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      if (_currentAccounts.isNotEmpty) {
        emit(AccountsActionError(errorMessage: msg, accounts: _currentAccounts));
      } else {
        emit(AccountsError(msg));
      }
    }
  }

  Future<void> decommissionAccount(String accountId) async {
    try {
      await deleteAccount(accountId);
      emit(const AccountOperationSuccess('Account decommissioned successfully'));
      await loadAccounts();
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      if (_currentAccounts.isNotEmpty) {
        emit(AccountsActionError(errorMessage: msg, accounts: _currentAccounts));
      } else {
        emit(AccountsError(msg));
      }
    }
  }
}
