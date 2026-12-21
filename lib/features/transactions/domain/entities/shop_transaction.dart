import 'package:equatable/equatable.dart';
import 'transaction_type.dart';

class TransactionMovement {
  final String accountName;
  final double amount;

  const TransactionMovement({
    required this.accountName,
    required this.amount,
  });
}

class ShopTransaction extends Equatable {
  final String id;
  final String? transactionNumber;
  final TransactionType type;
  final String? drawerAccountId;
  final String? shopAssetAccountId;
  final double grossAmount;
  final double commissionAmount;
  final double netAmount;
  final String? customerPhoneNumber;
  final String? customerName;
  final String? referenceTransactionNumber;
  final int? expenseCategory;
  final String? employeeName;
  final String? notes;
  final bool isCancelled;
  final String? cancelledAtUtc;
  final String? cancellationReason;
  final String createdAtUtc;
  final List<TransactionMovement> movements;

  const ShopTransaction({
    required this.id,
    this.transactionNumber,
    required this.type,
    this.drawerAccountId,
    this.shopAssetAccountId,
    required this.grossAmount,
    this.commissionAmount = 0.0,
    required this.netAmount,
    this.customerPhoneNumber,
    this.customerName,
    this.referenceTransactionNumber,
    this.expenseCategory,
    this.employeeName,
    this.notes,
    this.isCancelled = false,
    this.cancelledAtUtc,
    this.cancellationReason,
    required this.createdAtUtc,
    this.movements = const [],
  });

  @override
  List<Object?> get props => [
        id,
        transactionNumber,
        type,
        drawerAccountId,
        shopAssetAccountId,
        grossAmount,
        commissionAmount,
        netAmount,
        customerPhoneNumber,
        customerName,
        referenceTransactionNumber,
        expenseCategory,
        employeeName,
        notes,
        isCancelled,
        cancelledAtUtc,
        cancellationReason,
        createdAtUtc,
        movements,
      ];
}
