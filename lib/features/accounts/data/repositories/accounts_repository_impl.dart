import '../../../../core/error/error_handler.dart';
import '../../domain/entities/account.dart';
import '../../domain/repositories/accounts_repository.dart';
import '../datasources/accounts_remote_data_source.dart';
import '../models/create_account_request_model.dart';

class AccountsRepositoryImpl implements AccountsRepository {
  final AccountsRemoteDataSource remoteDataSource;

  AccountsRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Account>> getAccounts() async {
    try {
      return await remoteDataSource.getAccounts();
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<Account> createAccount({
    required String name,
    required String type,
    String? provider,
    required double openingBalance,
  }) async {
    try {
      final apiType = _mapApiType(type);
      final defaultProvider = (provider != null && provider.trim().isNotEmpty)
          ? provider.trim()
          : _getDefaultProviderForType(type);

      final request = CreateAccountRequestModel(
        name: name,
        type: apiType,
        provider: defaultProvider,
        openingBalance: openingBalance,
      );
      return await remoteDataSource.createAccount(request);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  static String _mapApiType(String type) {
    final lower = type.toLowerCase();
    if (lower == 'cashdrawer' || lower == 'drawer') {
      return 'CashDrawer';
    } else if (lower == 'fawry' || lower == 'aman' || lower == 'posmachine' || lower == 'fawrymachine' || lower == 'machine') {
      return 'Machine';
    } else {
      return 'CashWallet';
    }
  }

  static String _getDefaultProviderForType(String type) {
    switch (type) {
      case 'CashDrawer':
        return 'Drawer';
      case 'VodafoneWallet':
      case 'CashWallet':
      case 'Vodafone':
        return 'Vodafone';
      case 'POSMachine':
      case 'FawryMachine':
      case 'Fawry':
        return 'Fawry';
      case 'Aman':
        return 'Aman';
      default:
        return type.isNotEmpty ? type : 'Other';
    }
  }

  @override
  Future<Account> getAccountById(String accountId) async {
    try {
      return await remoteDataSource.getAccountById(accountId);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<Account> updateAccountState(String accountId, bool isActive) async {
    try {
      return await remoteDataSource.updateAccountState(accountId, isActive);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> deleteAccount(String accountId) async {
    try {
      await remoteDataSource.deleteAccount(accountId);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }
}
