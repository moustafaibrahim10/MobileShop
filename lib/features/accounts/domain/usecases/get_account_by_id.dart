import '../entities/account.dart';
import '../repositories/accounts_repository.dart';

class GetAccountById {
  final AccountsRepository repository;

  GetAccountById(this.repository);

  Future<Account> call(String accountId) async {
    return await repository.getAccountById(accountId);
  }
}
