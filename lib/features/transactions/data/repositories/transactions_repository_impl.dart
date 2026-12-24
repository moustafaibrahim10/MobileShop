import '../../../../core/error/error_handler.dart';
import '../../domain/entities/shop_transaction.dart';
import '../../domain/entities/transactions_page.dart';
import '../../domain/entities/transaction_type.dart';
import '../../domain/repositories/transactions_repository.dart';
import '../datasources/transactions_remote_data_source.dart';
import '../models/create_transaction_request_model.dart';
import '../models/drawer_income_request_model.dart';
import '../models/fawry_cash_out_request_model.dart';
import '../models/recharge_asset_request_model.dart';

class TransactionsRepositoryImpl implements TransactionsRepository {
  final TransactionsRemoteDataSource remoteDataSource;

  TransactionsRepositoryImpl(this.remoteDataSource);

  @override
  Future<TransactionsPage> getTransactions({
    required int pageNumber,
    required int pageSize,
  }) async {
    try {
      return await remoteDataSource.getTransactions(
        pageNumber: pageNumber,
        pageSize: pageSize,
      );
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<ShopTransaction> getTransactionById(String transactionId) async {
    try {
      return await remoteDataSource.getTransactionById(transactionId);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<ShopTransaction> createTransaction({
    required TransactionType type,
    String? drawerAccountId,
    String? shopAssetAccountId,
    required double grossAmount,
    double? commissionAmount,
    double? netAmount,
    String? customerPhoneNumber,
    String? customerName,
    String? referenceTransactionNumber,
    int? expenseCategory,
    String? employeeName,
    String? notes,
  }) async {
    try {
      final request = CreateTransactionRequestModel(
        type: type.backendValue,
        drawerAccountId: drawerAccountId,
        shopAssetAccountId: shopAssetAccountId,
        grossAmount: grossAmount,
        commissionAmount: commissionAmount,
        netAmount: netAmount,
        customerPhoneNumber: customerPhoneNumber,
        customerName: customerName,
        referenceTransactionNumber: referenceTransactionNumber,
        expenseCategory: expenseCategory,
        employeeName: employeeName,
        notes: notes,
      );
      return await remoteDataSource.createTransaction(request);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<ShopTransaction> createFawryCashOut({
    required String fawryMachineAccountId,
    required String drawerAccountId,
    required double grossAmount,
    required double commissionAmount,
    String? referenceTransactionNumber,
    String? customerName,
    String? notes,
  }) async {
    try {
      final request = FawryCashOutRequestModel(
        fawryMachineAccountId: fawryMachineAccountId,
        drawerAccountId: drawerAccountId,
        grossAmount: grossAmount,
        commissionAmount: commissionAmount,
        referenceTransactionNumber: referenceTransactionNumber,
        customerName: customerName,
        notes: notes,
      );
      return await remoteDataSource.createFawryCashOut(request);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<ShopTransaction> createDrawerIncome({
    String? drawerAccountId,
    required double amount,
    String? notes,
  }) async {
    try {
      final request = DrawerIncomeRequestModel(
        drawerAccountId: drawerAccountId,
        amount: amount,
        notes: notes,
      );
      return await remoteDataSource.createDrawerIncome(request);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<ShopTransaction> rechargeAsset({
    required String shopAssetAccountId,
    required double amount,
    required bool paidFromDrawer,
    String? drawerAccountId,
    String? referenceNumber,
    String? notes,
  }) async {
    try {
      if (paidFromDrawer && (drawerAccountId == null || drawerAccountId.isEmpty)) {
        throw ArgumentError('drawerAccountId is required when paidFromDrawer is true');
      }
      final request = RechargeAssetRequestModel(
        shopAssetAccountId: shopAssetAccountId,
        amount: amount,
        paidFromDrawer: paidFromDrawer,
        drawerAccountId: drawerAccountId,
        referenceNumber: referenceNumber,
        notes: notes,
      );
      return await remoteDataSource.rechargeAsset(request);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<ShopTransaction> cancelTransaction({
    required String transactionId,
    required String reason,
  }) async {
    try {
      return await remoteDataSource.cancelTransaction(transactionId, reason);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> searchWalletTransactions(String searchTerm) async {
    try {
      final models = await remoteDataSource.searchWalletTransactions(searchTerm);
      return models.map((m) => m.toJson()).toList();
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }
}
