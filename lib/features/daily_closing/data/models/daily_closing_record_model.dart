class DailyClosingRecordModel {
  final String id;
  final String shopId;
  final String accountId;
  final String accountName;
  final String accountType;
  final String date;
  final double openingBalance;
  final double expectedBalance;
  final double actualBalance;
  final double difference;
  final String closedBy;
  final String closedAtUtc;
  final String? notes;
  final int transactionCount;
  final double netProfit;

  const DailyClosingRecordModel({
    required this.id,
    required this.shopId,
    required this.accountId,
    required this.accountName,
    required this.accountType,
    required this.date,
    required this.openingBalance,
    required this.expectedBalance,
    required this.actualBalance,
    required this.difference,
    required this.closedBy,
    required this.closedAtUtc,
    this.notes,
    this.transactionCount = 0,
    this.netProfit = 0.0,
  });

  factory DailyClosingRecordModel.fromJson(Map<String, dynamic> json) {
    return DailyClosingRecordModel(
      id: json['id']?.toString() ?? '',
      shopId: json['shopId']?.toString() ?? '',
      accountId: json['accountId']?.toString() ?? '',
      accountName: json['accountName']?.toString() ?? '',
      accountType: json['accountType']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      expectedBalance: (json['expectedBalance'] as num?)?.toDouble() ?? 0.0,
      actualBalance: (json['actualBalance'] as num?)?.toDouble() ?? 0.0,
      difference: (json['difference'] as num?)?.toDouble() ?? 0.0,
      closedBy: json['closedBy']?.toString() ?? '',
      closedAtUtc: json['closedAtUtc']?.toString() ?? '',
      notes: json['notes']?.toString(),
      transactionCount: ((json['transactionCount'] ?? json['totalTransactions']) as num?)?.toInt() ?? 0,
      netProfit: ((json['netProfit'] ?? json['totalNetProfit']) as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopId': shopId,
      'accountId': accountId,
      'accountName': accountName,
      'accountType': accountType,
      'date': date,
      'openingBalance': openingBalance,
      'expectedBalance': expectedBalance,
      'actualBalance': actualBalance,
      'difference': difference,
      'closedBy': closedBy,
      'closedAtUtc': closedAtUtc,
      'notes': notes,
      'transactionCount': transactionCount,
      'netProfit': netProfit,
    };
  }
}
