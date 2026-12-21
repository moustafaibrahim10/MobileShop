import '../entities/shop_transaction.dart';
import '../repositories/transactions_repository.dart';

class CancelTransaction {
  final TransactionsRepository repository;

  CancelTransaction(this.repository);

  Future<ShopTransaction> call({
    required String transactionId,
    required String reason,
  }) async {
    return await repository.cancelTransaction(
      transactionId: transactionId,
      reason: reason,
    );
  }
}
