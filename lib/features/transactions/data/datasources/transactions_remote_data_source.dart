import '../../../../core/network/api_client.dart';
import '../models/cancel_transaction_request_model.dart';
import '../models/create_transaction_request_model.dart';
import '../models/drawer_income_request_model.dart';
import '../models/fawry_cash_out_request_model.dart';
import '../models/recharge_asset_request_model.dart';
import '../models/transaction_model.dart';
import '../models/wallet_transaction_model.dart';

abstract class TransactionsRemoteDataSource {
  Future<List<TransactionModel>> getTransactions();
  Future<TransactionModel> getTransactionById(String transactionId);
  Future<TransactionModel> createTransaction(CreateTransactionRequestModel request);
  Future<TransactionModel> createFawryCashOut(FawryCashOutRequestModel request);
  Future<TransactionModel> createDrawerIncome(DrawerIncomeRequestModel request);
  Future<TransactionModel> rechargeAsset(RechargeAssetRequestModel request);
  Future<TransactionModel> cancelTransaction(String transactionId, String reason);
  Future<List<WalletTransactionModel>> searchWalletTransactions(String searchTerm);
}

class TransactionsRemoteDataSourceImpl implements TransactionsRemoteDataSource {
  final TransactionsApiService apiService;
  final WalletTransactionsApiService walletApiService;

  TransactionsRemoteDataSourceImpl(this.apiService, this.walletApiService);

  @override
  Future<List<TransactionModel>> getTransactions() async {
    final response = await apiService.getTransactions();
    List<dynamic> items = [];
    if (response is List) {
      items = response;
    } else if (response is Map<String, dynamic>) {
      items = (response['items'] ?? response['data'] ?? response['transactions']) as List<dynamic>? ?? [];
    }

    final List<TransactionModel> result = [];
    for (final item in items) {
      if (item is Map<String, dynamic>) {
        try {
          result.add(TransactionModel.fromJson(item));
        } catch (e) {
          // Log or ignore individual item parsing failure
        }
      }
    }
    return result;
  }

  @override
  Future<TransactionModel> getTransactionById(String transactionId) async {
    return await apiService.getTransactionById(transactionId);
  }

  @override
  Future<TransactionModel> createTransaction(CreateTransactionRequestModel request) async {
    return await apiService.createTransaction(request);
  }

  @override
  Future<TransactionModel> createFawryCashOut(FawryCashOutRequestModel request) async {
    return await apiService.createFawryCashOut(request);
  }

  @override
  Future<TransactionModel> createDrawerIncome(DrawerIncomeRequestModel request) async {
    return await apiService.createDrawerIncome(request);
  }

  @override
  Future<TransactionModel> rechargeAsset(RechargeAssetRequestModel request) async {
    return await apiService.rechargeAsset(request);
  }

  @override
  Future<TransactionModel> cancelTransaction(String transactionId, String reason) async {
    return await apiService.cancelTransaction(
      transactionId,
      CancelTransactionRequestModel(reason: reason),
    );
  }

  @override
  Future<List<WalletTransactionModel>> searchWalletTransactions(String searchTerm) async {
    return await walletApiService.searchWalletTransactions(searchTerm);
  }
}
