import '../entities/account.dart';

abstract class AccountsRepository {
  Future<List<Account>> getAccounts();
  Future<Account> createAccount({
    required String name,
    required String type,
    String? provider,
    required double openingBalance,
  });
  Future<Account> getAccountById(String accountId);
  Future<Account> updateAccountState(String accountId, bool isActive);
  Future<void> deleteAccount(String accountId);
}
