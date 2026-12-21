import '../../domain/entities/shop_transaction.dart';
import '../../domain/entities/transaction_type.dart';

class TransactionModel extends ShopTransaction {
  const TransactionModel({
    required super.id,
    super.transactionNumber,
    required super.type,
    super.drawerAccountId,
    super.shopAssetAccountId,
    required super.grossAmount,
    super.commissionAmount = 0.0,
    required super.netAmount,
    super.customerPhoneNumber,
    super.customerName,
    super.referenceTransactionNumber,
    super.expenseCategory,
    super.employeeName,
    super.notes,
    super.isCancelled = false,
    super.cancelledAtUtc,
    super.cancellationReason,
    required super.createdAtUtc,
    super.movements,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? '',
      transactionNumber: json['transactionNumber']?.toString(),
      type: TransactionType.fromString((json['type'] ?? json['transactionType'])?.toString()),
      drawerAccountId: json['drawerAccountId']?.toString(),
      shopAssetAccountId: json['shopAssetAccountId']?.toString(),
      grossAmount: ((json['grossAmount'] ?? json['amount']) as num?)?.toDouble() ?? 0.0,
      commissionAmount: ((json['commissionAmount'] ?? json['commission']) as num?)?.toDouble() ?? 0.0,
      netAmount: ((json['netAmount'] ?? json['amount']) as num?)?.toDouble() ?? 0.0,
      customerPhoneNumber: json['customerPhoneNumber']?.toString(),
      customerName: json['customerName']?.toString(),
      referenceTransactionNumber: json['referenceTransactionNumber']?.toString(),
      expenseCategory: json['expenseCategory'] is num
          ? (json['expenseCategory'] as num).toInt()
          : int.tryParse(json['expenseCategory']?.toString() ?? ''),
      employeeName: json['employeeName']?.toString(),
      notes: json['notes']?.toString(),
      isCancelled: json['isCancelled'] == true ||
          json['status']?.toString().toLowerCase() == 'cancelled' ||
          (json['cancelledAtUtc'] != null && json['cancelledAtUtc'].toString().isNotEmpty) ||
          (json['notes']?.toString().startsWith('[CANCELLED:') ?? false),
      cancelledAtUtc: json['cancelledAtUtc']?.toString(),
      cancellationReason: json['cancellationReason']?.toString(),
      createdAtUtc: json['createdAtUtc']?.toString() ?? '',
      movements: (json['movements'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(
            (movement) => TransactionMovement(
              accountName: movement['accountName']?.toString() ?? '',
              amount: (movement['amount'] as num?)?.toDouble() ?? 0.0,
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transactionNumber': transactionNumber,
      'type': type.backendValue,
      'drawerAccountId': drawerAccountId,
      'shopAssetAccountId': shopAssetAccountId,
      'grossAmount': grossAmount,
      'commissionAmount': commissionAmount,
      'netAmount': netAmount,
      'customerPhoneNumber': customerPhoneNumber,
      'customerName': customerName,
      'referenceTransactionNumber': referenceTransactionNumber,
      'expenseCategory': expenseCategory,
      'employeeName': employeeName,
      'notes': notes,
      'isCancelled': isCancelled,
      'cancelledAtUtc': cancelledAtUtc,
      'cancellationReason': cancellationReason,
      'createdAtUtc': createdAtUtc,
    };
  }
}
