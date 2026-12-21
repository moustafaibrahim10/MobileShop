import '../repositories/accounts_repository.dart';

class DeleteAccount {
  final AccountsRepository repository;

  DeleteAccount(this.repository);

  Future<void> call(String accountId) async {
    return await repository.deleteAccount(accountId);
  }
}
