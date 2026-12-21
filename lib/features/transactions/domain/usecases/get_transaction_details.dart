import '../entities/shop_transaction.dart';
import '../repositories/transactions_repository.dart';

class GetTransactionDetails {
  final TransactionsRepository repository;

  GetTransactionDetails(this.repository);

  Future<ShopTransaction> call(String id) async {
    return await repository.getTransactionById(id);
  }
}
