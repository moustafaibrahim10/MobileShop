import '../entities/shop_transaction.dart';
import '../entities/transaction_type.dart';
import '../repositories/transactions_repository.dart';

class CreateTransaction {
  final TransactionsRepository repository;

  CreateTransaction(this.repository);

  Future<ShopTransaction> call({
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
    return await repository.createTransaction(
      type: type,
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
  }
}
