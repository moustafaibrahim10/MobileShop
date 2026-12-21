class ReportChannelStatModel {
  final String channelName;
  final int transactionCount;
  final double totalGrossAmount;
  final double totalCommissionEarned;

  const ReportChannelStatModel({
    required this.channelName,
    required this.transactionCount,
    required this.totalGrossAmount,
    required this.totalCommissionEarned,
  });

  factory ReportChannelStatModel.fromJson(Map<String, dynamic> json) {
    return ReportChannelStatModel(
      channelName: json['channelName']?.toString() ?? '',
      transactionCount: (json['transactionCount'] as num?)?.toInt() ?? 0,
      totalGrossAmount: (json['totalGrossAmount'] as num?)?.toDouble() ?? 0.0,
      totalCommissionEarned: (json['totalCommissionEarned'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'channelName': channelName,
      'transactionCount': transactionCount,
      'totalGrossAmount': totalGrossAmount,
      'totalCommissionEarned': totalCommissionEarned,
    };
  }
}

class ExpenseCategoryStatModel {
  final String category;
  final double totalAmount;
  final int count;

  const ExpenseCategoryStatModel({
    required this.category,
    required this.totalAmount,
    this.count = 1,
  });

  factory ExpenseCategoryStatModel.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryStatModel(
      category: json['category']?.toString() ?? json['categoryName']?.toString() ?? 'General',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      count: (json['count'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'totalAmount': totalAmount,
      'count': count,
    };
  }
}

class EmployeeAdvanceStatModel {
  final String employeeName;
  final double totalAmount;

  const EmployeeAdvanceStatModel({
    required this.employeeName,
    required this.totalAmount,
  });

  factory EmployeeAdvanceStatModel.fromJson(Map<String, dynamic> json) {
    return EmployeeAdvanceStatModel(
      employeeName: json['employeeName']?.toString() ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employeeName': employeeName,
      'totalAmount': totalAmount,
    };
  }
}

class DailyReportModel {
  final String date;
  final int totalTransactions;
  final double totalGrossVolume;
  final double totalCommissionsEarned;
  final double totalOperationalExpenses;
  final double netProfit;
  final double totalEmployeeAdvances;
  final List<ReportChannelStatModel> channels;
  final List<ExpenseCategoryStatModel> operationalExpensesByCategory;
  final List<EmployeeAdvanceStatModel> employeeAdvancesByEmployee;
  final double totalDrawerCashIn;
  final double totalDrawerCashOut;
  final double drawerClosingDiscrepancy;

  const DailyReportModel({
    required this.date,
    required this.totalTransactions,
    required this.totalGrossVolume,
    required this.totalCommissionsEarned,
    required this.totalOperationalExpenses,
    required this.netProfit,
    required this.totalEmployeeAdvances,
    required this.channels,
    required this.operationalExpensesByCategory,
    required this.employeeAdvancesByEmployee,
    required this.totalDrawerCashIn,
    required this.totalDrawerCashOut,
    required this.drawerClosingDiscrepancy,
  });

  factory DailyReportModel.fromJson(Map<String, dynamic> json) {
    return DailyReportModel(
      date: json['date']?.toString() ?? '',
      totalTransactions: (json['totalTransactions'] as num?)?.toInt() ?? 0,
      totalGrossVolume: (json['totalGrossVolume'] as num?)?.toDouble() ?? 0.0,
      totalCommissionsEarned: (json['totalCommissionsEarned'] as num?)?.toDouble() ?? (json['totalCommissions'] as num?)?.toDouble() ?? 0.0,
      totalOperationalExpenses: (json['totalOperationalExpenses'] as num?)?.toDouble() ?? (json['totalExpenses'] as num?)?.toDouble() ?? 0.0,
      netProfit: (json['netProfit'] as num?)?.toDouble() ?? 0.0,
      totalEmployeeAdvances: (json['totalEmployeeAdvances'] as num?)?.toDouble() ?? (json['totalAdvances'] as num?)?.toDouble() ?? 0.0,
      channels: (json['channels'] as List<dynamic>?)
              ?.map((item) => ReportChannelStatModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      operationalExpensesByCategory: (json['operationalExpensesByCategory'] as List<dynamic>?)
              ?.map((item) => ExpenseCategoryStatModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      employeeAdvancesByEmployee: (json['employeeAdvancesByEmployee'] as List<dynamic>?)
              ?.map((item) => EmployeeAdvanceStatModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      totalDrawerCashIn: (json['totalDrawerCashIn'] as num?)?.toDouble() ?? 0.0,
      totalDrawerCashOut: (json['totalDrawerCashOut'] as num?)?.toDouble() ?? 0.0,
      drawerClosingDiscrepancy: (json['drawerClosingDiscrepancy'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'totalTransactions': totalTransactions,
      'totalGrossVolume': totalGrossVolume,
      'totalCommissionsEarned': totalCommissionsEarned,
      'totalOperationalExpenses': totalOperationalExpenses,
      'netProfit': netProfit,
      'totalEmployeeAdvances': totalEmployeeAdvances,
      'channels': channels.map((e) => e.toJson()).toList(),
      'operationalExpensesByCategory': operationalExpensesByCategory.map((e) => e.toJson()).toList(),
      'employeeAdvancesByEmployee': employeeAdvancesByEmployee.map((e) => e.toJson()).toList(),
      'totalDrawerCashIn': totalDrawerCashIn,
      'totalDrawerCashOut': totalDrawerCashOut,
      'drawerClosingDiscrepancy': drawerClosingDiscrepancy,
    };
  }
}
