import 'package:flutter_test/flutter_test.dart';
import 'package:flow/features/transactions/domain/entities/shop_transaction.dart';
import 'package:flow/features/transactions/domain/entities/transaction_type.dart';
import 'package:flow/features/transactions/domain/entities/transactions_page.dart';
import 'package:flow/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:flow/features/transactions/domain/usecases/cancel_transaction.dart';
import 'package:flow/features/transactions/domain/usecases/create_transaction.dart';
import 'package:flow/features/transactions/domain/usecases/get_transaction_details.dart';
import 'package:flow/features/transactions/domain/usecases/get_transactions.dart';
import 'package:flow/features/transactions/presentation/cubit/transactions_cubit.dart';
import 'package:flow/features/transactions/presentation/cubit/transactions_state.dart';

void main() {
  test('loads pages of 50 only when the next page is requested', () async {
    final repository = _PagedTransactionsRepository({
      1: TransactionsPage(
        transactions: [_transaction('transaction-1')],
        hasMore: true,
      ),
      2: TransactionsPage(
        transactions: [_transaction('transaction-2')],
        hasMore: false,
      ),
    });
    final cubit = TransactionsCubit(
      getTransactions: GetTransactions(repository),
      getTransactionDetails: GetTransactionDetails(repository),
      createTransaction: CreateTransaction(repository),
      cancelTransaction: CancelTransaction(repository),
      repository: repository,
    );

    await cubit.loadTransactions();
    expect(repository.requestedPages, [(1, 50)]);
    expect((cubit.state as TransactionsLoaded).transactions.length, 1);

    await cubit.loadMoreTransactions();

    final loaded = cubit.state as TransactionsLoaded;
    expect(repository.requestedPages, [(1, 50), (2, 50)]);
    expect(loaded.transactions.map((transaction) => transaction.id), [
      'transaction-1',
      'transaction-2',
    ]);
    expect(loaded.hasMore, isFalse);

    await cubit.loadMoreTransactions();
    expect(repository.requestedPages, [(1, 50), (2, 50)]);
    await cubit.close();
  });
}

ShopTransaction _transaction(String id) => ShopTransaction(
  id: id,
  type: TransactionType.saleCash,
  grossAmount: 100,
  netAmount: 100,
  createdAtUtc: '',
);

class _PagedTransactionsRepository implements TransactionsRepository {
  final Map<int, TransactionsPage> pages;
  final List<(int, int)> requestedPages = [];

  _PagedTransactionsRepository(this.pages);

  @override
  Future<TransactionsPage> getTransactions({
    required int pageNumber,
    required int pageSize,
  }) async {
    requestedPages.add((pageNumber, pageSize));
    return pages[pageNumber]!;
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
