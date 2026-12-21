class DailyClosingAccountPreviewModel {
  final String accountId;
  final String accountName;
  final String accountType;
  final double openingBalance;
  final double totalCashIn;
  final double totalCashOut;
  final double netMovement;
  final double expectedBalance;
  final double currentLiveBalance;

  const DailyClosingAccountPreviewModel({
    required this.accountId,
    required this.accountName,
    required this.accountType,
    required this.openingBalance,
    required this.totalCashIn,
    required this.totalCashOut,
    required this.netMovement,
    required this.expectedBalance,
    required this.currentLiveBalance,
  });

  factory DailyClosingAccountPreviewModel.fromJson(Map<String, dynamic> json) {
    return DailyClosingAccountPreviewModel(
      accountId: json['accountId']?.toString() ?? '',
      accountName: json['accountName']?.toString() ?? '',
      accountType: json['accountType']?.toString() ?? '',
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      totalCashIn: (json['totalCashIn'] as num?)?.toDouble() ?? 0.0,
      totalCashOut: (json['totalCashOut'] as num?)?.toDouble() ?? 0.0,
      netMovement: (json['netMovement'] as num?)?.toDouble() ?? 0.0,
      expectedBalance: (json['expectedBalance'] as num?)?.toDouble() ?? 0.0,
      currentLiveBalance: (json['currentLiveBalance'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'accountName': accountName,
      'accountType': accountType,
      'openingBalance': openingBalance,
      'totalCashIn': totalCashIn,
      'totalCashOut': totalCashOut,
      'netMovement': netMovement,
      'expectedBalance': expectedBalance,
      'currentLiveBalance': currentLiveBalance,
    };
  }
}

class DailyClosingPreviewModel {
  final String date;
  final List<DailyClosingAccountPreviewModel> accounts;
  final double totalDrawerExpectedCash;
  final double openingBalance;
  final double totalInflows;
  final double totalOutflows;
  final double totalCommissions;
  final double totalExpenses;
  final double totalAdvances;
  final double totalDrawerIncome;
  final double netProfit;
  final int transactionCount;

  const DailyClosingPreviewModel({
    required this.date,
    required this.accounts,
    required this.totalDrawerExpectedCash,
    this.openingBalance = 0.0,
    this.totalInflows = 0.0,
    this.totalOutflows = 0.0,
    this.totalCommissions = 0.0,
    this.totalExpenses = 0.0,
    this.totalAdvances = 0.0,
    this.totalDrawerIncome = 0.0,
    this.netProfit = 0.0,
    this.transactionCount = 0,
  });

  factory DailyClosingPreviewModel.fromJson(Map<String, dynamic> json) {
    return DailyClosingPreviewModel(
      date: json['date']?.toString() ?? '',
      accounts: (json['accounts'] as List<dynamic>?)
              ?.map((e) => DailyClosingAccountPreviewModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      totalDrawerExpectedCash: (json['totalDrawerExpectedCash'] as num?)?.toDouble() ?? 0.0,
            openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
            totalInflows: (json['totalInflows'] as num?)?.toDouble() ?? 0.0,
            totalOutflows: (json['totalOutflows'] as num?)?.toDouble() ?? 0.0,
            totalCommissions: (json['totalCommissions'] as num?)?.toDouble() ?? 0.0,
            totalExpenses: (json['totalExpenses'] as num?)?.toDouble() ?? 0.0,
            totalAdvances: (json['totalAdvances'] as num?)?.toDouble() ?? 0.0,
            totalDrawerIncome: (json['totalDrawerIncome'] as num?)?.toDouble() ?? 0.0,
            netProfit: (json['netProfit'] as num?)?.toDouble() ?? 0.0,
            transactionCount: (json['transactionCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'accounts': accounts.map((e) => e.toJson()).toList(),
      'totalDrawerExpectedCash': totalDrawerExpectedCash,
      'openingBalance': openingBalance,
      'totalInflows': totalInflows,
      'totalOutflows': totalOutflows,
      'totalCommissions': totalCommissions,
      'totalExpenses': totalExpenses,
      'totalAdvances': totalAdvances,
      'totalDrawerIncome': totalDrawerIncome,
      'netProfit': netProfit,
      'transactionCount': transactionCount,
    };
  }
}
