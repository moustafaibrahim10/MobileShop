import 'package:flutter_test/flutter_test.dart';
import 'package:flow/core/network/api_client.dart';
import 'package:flow/features/transactions/data/datasources/transactions_remote_data_source.dart';

void main() {
  test('loads only the requested 50-item page', () async {
    final apiService = _PagedTransactionsApiService([
      {
        'items': [_transaction('transaction-1'), _transaction('transaction-2')],
        'totalPages': 3,
      },
      {
        'items': [_transaction('transaction-3')],
        'totalPages': 3,
      },
    ]);
    final dataSource = TransactionsRemoteDataSourceImpl(
      apiService,
      _UnusedWalletTransactionsApiService(),
    );

    final result = await dataSource.getTransactions(
      pageNumber: 1,
      pageSize: 50,
    );

    expect(result.transactions.map((transaction) => transaction.id), [
      'transaction-1',
      'transaction-2',
    ]);
    expect(result.hasMore, isTrue);
    expect(apiService.requestedPages, [1]);
    expect(apiService.requestedPageSizes, [50]);
  });

  test('marks the final page as complete from the server page count', () async {
    final apiService = _PagedTransactionsApiService([
      {
        'items': [_transaction('transaction-1')],
        'totalPages': 2,
      },
      {
        'items': [_transaction('transaction-2')],
        'totalPages': 2,
      },
    ]);
    final dataSource = TransactionsRemoteDataSourceImpl(
      apiService,
      _UnusedWalletTransactionsApiService(),
    );

    final result = await dataSource.getTransactions(
      pageNumber: 2,
      pageSize: 50,
    );

    expect(result.transactions.single.id, 'transaction-2');
    expect(result.hasMore, isFalse);
    expect(apiService.requestedPages, [2]);
  });
}

Map<String, dynamic> _transaction(String id) => {
  'id': id,
  'type': 'SaleCash',
  'grossAmount': 100,
  'netAmount': 100,
  'createdAtUtc': '2026-12-24T00:00:00Z',
};

class _PagedTransactionsApiService implements TransactionsApiService {
  final List<dynamic> responses;
  final List<int> requestedPages = [];
  final List<int> requestedPageSizes = [];

  _PagedTransactionsApiService(this.responses);

  @override
  Future<dynamic> getTransactions({
    int pageNumber = 1,
    int pageSize = 50,
  }) async {
    requestedPages.add(pageNumber);
    requestedPageSizes.add(pageSize);
    return responses[pageNumber - 1];
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedWalletTransactionsApiService
    implements WalletTransactionsApiService {
  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
