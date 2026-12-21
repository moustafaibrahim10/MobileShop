import '../entities/account.dart';
import '../repositories/accounts_repository.dart';

class UpdateAccount {
  final AccountsRepository repository;

  UpdateAccount(this.repository);

  Future<Account> call({
    required String accountId,
    required bool isActive,
  }) async {
    return await repository.updateAccountState(accountId, isActive);
  }
}
