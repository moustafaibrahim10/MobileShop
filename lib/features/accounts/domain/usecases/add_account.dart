import '../entities/account.dart';
import '../repositories/accounts_repository.dart';

class AddAccount {
  final AccountsRepository repository;

  AddAccount(this.repository);

  Future<Account> call({
    required String name,
    required String type,
    String? provider,
    required double openingBalance,
  }) async {
    return await repository.createAccount(
      name: name,
      type: type,
      provider: provider,
      openingBalance: openingBalance,
    );
  }
}
