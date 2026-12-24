import '../entities/transactions_page.dart';
import '../repositories/transactions_repository.dart';

class GetTransactions {
  final TransactionsRepository repository;

  GetTransactions(this.repository);

  Future<TransactionsPage> call({
    int pageNumber = 1,
    int pageSize = 50,
  }) async {
    return await repository.getTransactions(
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
  }
}
