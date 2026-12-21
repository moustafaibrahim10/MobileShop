import '../entities/account.dart';
import '../repositories/accounts_repository.dart';

class GetAccounts {
  final AccountsRepository repository;

  GetAccounts(this.repository);

  Future<List<Account>> call() async {
    return await repository.getAccounts();
  }
}
