import 'daily_report_model.dart';

class DailyBreakdownItemModel {
  final String date;
  final int transactionCount;
  final double grossVolume;
  final double commissions;
  final double operationalExpenses;
  final double netProfit;
  final double employeeAdvances;

  const DailyBreakdownItemModel({
    required this.date,
    required this.transactionCount,
    required this.grossVolume,
    required this.commissions,
    required this.operationalExpenses,
    required this.netProfit,
    required this.employeeAdvances,
  });

  factory DailyBreakdownItemModel.fromJson(Map<String, dynamic> json) {
    return DailyBreakdownItemModel(
      date: json['date']?.toString() ?? '',
      transactionCount: (json['transactionCount'] as num?)?.toInt() ?? 0,
      grossVolume: (json['grossVolume'] as num?)?.toDouble() ?? 0.0,
      commissions: (json['commissions'] as num?)?.toDouble() ?? 0.0,
      operationalExpenses: (json['operationalExpenses'] as num?)?.toDouble() ?? 0.0,
      netProfit: (json['netProfit'] as num?)?.toDouble() ?? 0.0,
      employeeAdvances: (json['employeeAdvances'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'transactionCount': transactionCount,
      'grossVolume': grossVolume,
      'commissions': commissions,
      'operationalExpenses': operationalExpenses,
      'netProfit': netProfit,
      'employeeAdvances': employeeAdvances,
    };
  }
}

class FinancialSummaryReportModel {
  final String startDate;
  final String endDate;
  final int totalDays;
  final int totalTransactions;
  final double totalGrossVolume;
  final double totalCommissionsEarned;
  final double totalOperationalExpenses;
  final double netProfit;
  final double totalEmployeeAdvances;
  final List<ReportChannelStatModel> channels;
  final List<ExpenseCategoryStatModel> operationalExpensesByCategory;
  final List<EmployeeAdvanceStatModel> employeeAdvancesByEmployee;
  final List<DailyBreakdownItemModel> dailyBreakdown;

  const FinancialSummaryReportModel({
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.totalTransactions,
    required this.totalGrossVolume,
    required this.totalCommissionsEarned,
    required this.totalOperationalExpenses,
    required this.netProfit,
    required this.totalEmployeeAdvances,
    required this.channels,
    required this.operationalExpensesByCategory,
    required this.employeeAdvancesByEmployee,
    required this.dailyBreakdown,
  });

  factory FinancialSummaryReportModel.fromJson(Map<String, dynamic> json) {
    return FinancialSummaryReportModel(
      startDate: json['startDate']?.toString() ?? '',
      endDate: json['endDate']?.toString() ?? '',
      totalDays: (json['totalDays'] as num?)?.toInt() ?? 0,
      totalTransactions: (json['totalTransactions'] as num?)?.toInt() ?? 0,
      totalGrossVolume: (json['totalGrossVolume'] as num?)?.toDouble() ?? 0.0,
      totalCommissionsEarned: (json['totalCommissionsEarned'] as num?)?.toDouble() ?? (json['totalCommissions'] as num?)?.toDouble() ?? 0.0,
      totalOperationalExpenses: (json['totalOperationalExpenses'] as num?)?.toDouble() ?? (json['totalExpenses'] as num?)?.toDouble() ?? 0.0,
      netProfit: (json['netProfit'] as num?)?.toDouble() ?? 0.0,
      totalEmployeeAdvances: (json['totalEmployeeAdvances'] as num?)?.toDouble() ?? (json['totalAdvances'] as num?)?.toDouble() ?? 0.0,
      channels: (json['channels'] as List<dynamic>?)
              ?.map((e) => ReportChannelStatModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      operationalExpensesByCategory: (json['operationalExpensesByCategory'] as List<dynamic>?)
              ?.map((e) => ExpenseCategoryStatModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      employeeAdvancesByEmployee: (json['employeeAdvancesByEmployee'] as List<dynamic>?)
              ?.map((e) => EmployeeAdvanceStatModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      dailyBreakdown: (json['dailyBreakdown'] as List<dynamic>?)
              ?.map((e) => DailyBreakdownItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startDate': startDate,
      'endDate': endDate,
      'totalDays': totalDays,
      'totalTransactions': totalTransactions,
      'totalGrossVolume': totalGrossVolume,
      'totalCommissionsEarned': totalCommissionsEarned,
      'totalOperationalExpenses': totalOperationalExpenses,
      'netProfit': netProfit,
      'totalEmployeeAdvances': totalEmployeeAdvances,
      'channels': channels.map((e) => e.toJson()).toList(),
      'operationalExpensesByCategory': operationalExpensesByCategory.map((e) => e.toJson()).toList(),
      'employeeAdvancesByEmployee': employeeAdvancesByEmployee.map((e) => e.toJson()).toList(),
      'dailyBreakdown': dailyBreakdown.map((e) => e.toJson()).toList(),
    };
  }
}
