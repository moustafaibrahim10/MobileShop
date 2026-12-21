import '../entities/shop_transaction.dart';
import '../repositories/transactions_repository.dart';

class GetTransactions {
  final TransactionsRepository repository;

  GetTransactions(this.repository);

  Future<List<ShopTransaction>> call() async {
    return await repository.getTransactions();
  }
}
