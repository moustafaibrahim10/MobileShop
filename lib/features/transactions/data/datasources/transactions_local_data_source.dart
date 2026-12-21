import '../../../../core/services/local_storage_service.dart';

abstract class TransactionsLocalDataSource {
  Future<void> cacheTransactions(List<dynamic> transactions);
}

class TransactionsLocalDataSourceImpl implements TransactionsLocalDataSource {
  final LocalStorageService localStorageService;

  TransactionsLocalDataSourceImpl(this.localStorageService);

  @override
  Future<void> cacheTransactions(List<dynamic> transactions) async {}
}
