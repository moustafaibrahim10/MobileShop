import '../entities/shop_transaction.dart';
import '../repositories/transactions_repository.dart';

class CreateFawryCashOut {
  final TransactionsRepository repository;

  CreateFawryCashOut(this.repository);

  Future<ShopTransaction> call({
    required String fawryMachineAccountId,
    required String drawerAccountId,
    required double grossAmount,
    required double commissionAmount,
    String? referenceTransactionNumber,
    String? customerName,
    String? notes,
  }) async {
    return await repository.createFawryCashOut(
      fawryMachineAccountId: fawryMachineAccountId,
      drawerAccountId: drawerAccountId,
      grossAmount: grossAmount,
      commissionAmount: commissionAmount,
      referenceTransactionNumber: referenceTransactionNumber,
      customerName: customerName,
      notes: notes,
    );
  }
}
