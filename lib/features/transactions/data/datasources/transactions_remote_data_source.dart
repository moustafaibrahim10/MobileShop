import '../../../../core/network/api_client.dart';
import '../../domain/entities/transactions_page.dart';
import '../models/cancel_transaction_request_model.dart';
import '../models/create_transaction_request_model.dart';
import '../models/drawer_income_request_model.dart';
import '../models/fawry_cash_out_request_model.dart';
import '../models/recharge_asset_request_model.dart';
import '../models/transaction_model.dart';
import '../models/wallet_transaction_model.dart';

abstract class TransactionsRemoteDataSource {
  Future<TransactionsPage> getTransactions({
    required int pageNumber,
    required int pageSize,
  });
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
  Future<TransactionsPage> getTransactions({
    required int pageNumber,
    required int pageSize,
  }) async {
    final response = await apiService.getTransactions(
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
    final page = _transactionPageFromResponse(response, pageNumber, pageSize);
    final transactions = <TransactionModel>[];
    for (final item in page.items) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException(
          'Transaction response contains an invalid item',
        );
      }

      transactions.add(TransactionModel.fromJson(item));
    }

    return TransactionsPage(
      transactions: transactions,
      hasMore: page.hasMore,
    );
  }

  _TransactionPage _transactionPageFromResponse(
    dynamic response,
    int pageNumber,
    int pageSize,
  ) {
    if (response is List) {
      return _TransactionPage(
        items: response,
        hasMore: response.length >= pageSize,
      );
    }
    if (response is! Map<String, dynamic>) {
      throw const FormatException('Transaction response has an invalid format');
    }

    final nestedData = response['data'];
    final data = nestedData is Map<String, dynamic> ? nestedData : response;
    final rawItems =
        data['items'] ??
        data['transactions'] ??
        (nestedData is List ? nestedData : null);
    if (rawItems is! List) {
      throw const FormatException(
        'Transaction response does not contain a transaction list',
      );
    }

    final totalPagesValue =
        response['totalPages'] ??
        response['pageCount'] ??
        data['totalPages'] ??
        data['pageCount'];
    final totalPages = totalPagesValue is num
        ? totalPagesValue.toInt()
        : int.tryParse(totalPagesValue?.toString() ?? '');
    final hasMoreValue =
        response['hasMore'] ??
        response['hasNextPage'] ??
        data['hasMore'] ??
        data['hasNextPage'];
    final hasMore = hasMoreValue is bool
        ? hasMoreValue
        : totalPages != null
        ? pageNumber < totalPages
        : rawItems.length >= pageSize;
    return _TransactionPage(items: rawItems, hasMore: hasMore);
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

class _TransactionPage {
  final List<dynamic> items;
  final bool hasMore;

  const _TransactionPage({required this.items, required this.hasMore});
}
