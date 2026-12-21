import '../../../../core/network/api_client.dart';
import '../models/account_model.dart';
import '../models/create_account_request_model.dart';
import '../models/update_account_state_request_model.dart';

abstract class AccountsRemoteDataSource {
  Future<List<AccountModel>> getAccounts();
  Future<AccountModel> createAccount(CreateAccountRequestModel request);
  Future<AccountModel> getAccountById(String accountId);
  Future<AccountModel> updateAccountState(String accountId, bool isActive);
  Future<void> deleteAccount(String accountId);
}

class AccountsRemoteDataSourceImpl implements AccountsRemoteDataSource {
  final AccountsApiService apiService;

  AccountsRemoteDataSourceImpl(this.apiService);

  @override
  Future<List<AccountModel>> getAccounts() async {
    final response = await apiService.getAccounts();
    if (response is List) {
      return response.map((e) => AccountModel.fromJson(e as Map<String, dynamic>)).toList();
    } else if (response is Map<String, dynamic>) {
      final list = (response['items'] ?? response['data']) as List<dynamic>? ?? [];
      return list.map((e) => AccountModel.fromJson(e as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<AccountModel> createAccount(CreateAccountRequestModel request) async {
    return await apiService.createAccount(request);
  }

  @override
  Future<AccountModel> getAccountById(String accountId) async {
    return await apiService.getAccountById(accountId);
  }

  @override
  Future<AccountModel> updateAccountState(String accountId, bool isActive) async {
    return await apiService.updateAccountState(
      accountId,
      UpdateAccountStateRequestModel(isActive: isActive),
    );
  }

  @override
  Future<void> deleteAccount(String accountId) async {
    await apiService.deleteAccount(accountId);
  }
}
