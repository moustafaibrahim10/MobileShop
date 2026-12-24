import '../entities/shop_transaction.dart';
import '../entities/transactions_page.dart';
import '../entities/transaction_type.dart';

abstract class TransactionsRepository {
  Future<TransactionsPage> getTransactions({
    required int pageNumber,
    required int pageSize,
  });
  Future<ShopTransaction> getTransactionById(String transactionId);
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
  });
  Future<ShopTransaction> cancelTransaction({
    required String transactionId,
    required String reason,
  });
  Future<ShopTransaction> createFawryCashOut({
    required String fawryMachineAccountId,
    required String drawerAccountId,
    required double grossAmount,
    required double commissionAmount,
    String? referenceTransactionNumber,
    String? customerName,
    String? notes,
  });
  Future<ShopTransaction> createDrawerIncome({
    String? drawerAccountId,
    required double amount,
    String? notes,
  });
  Future<ShopTransaction> rechargeAsset({
    required String shopAssetAccountId,
    required double amount,
    required bool paidFromDrawer,
    String? drawerAccountId,
    String? referenceNumber,
    String? notes,
  });
  Future<List<Map<String, dynamic>>> searchWalletTransactions(String searchTerm);
}
