import '../entities/account.dart';
import '../repositories/accounts_repository.dart';

class DeactivateAccount {
  final AccountsRepository repository;

  DeactivateAccount(this.repository);

  Future<Account> call(String accountId) async {
    return await repository.updateAccountState(accountId, false);
  }
}
