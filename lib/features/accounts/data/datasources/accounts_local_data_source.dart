import '../../../../core/services/local_storage_service.dart';

abstract class AccountsLocalDataSource {
  Future<void> cacheAccounts(List<dynamic> accounts);
}

class AccountsLocalDataSourceImpl implements AccountsLocalDataSource {
  final LocalStorageService localStorageService;

  AccountsLocalDataSourceImpl(this.localStorageService);

  @override
  Future<void> cacheAccounts(List<dynamic> accounts) async {
    // Cache locally if needed
  }
}
