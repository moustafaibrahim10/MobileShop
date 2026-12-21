// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flow POS Manager';

  @override
  String get tabHome => 'Home';

  @override
  String get tabTransactions => 'Transactions';

  @override
  String get tabAccounts => 'Assets & Accounts';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabSettings => 'Settings';

  @override
  String get todayOverview => 'Today Overview';

  @override
  String get liveAccounts => 'Live Assets & Accounts';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get newTransaction => 'New Transaction';

  @override
  String get dailyClosing => 'Daily Closing';

  @override
  String get addAccount => 'Add Machine / Asset';

  @override
  String get typeVodafoneWithdrawal => 'Cash Withdrawal';

  @override
  String get typeVodafoneTransfer => 'Cash Transfer';

  @override
  String cashWithdrawalByProvider(String provider) {
    return '$provider Cash Withdrawal';
  }

  @override
  String cashTransferByProvider(String provider) {
    return '$provider Cash Transfer';
  }

  @override
  String get typeFawryBill => 'Bill Payment';

  @override
  String billPaymentByMachine(String machine) {
    return '$machine Bill Payment';
  }

  @override
  String get typeSaleCash => 'Cash Sale';

  @override
  String get typeExpense => 'Operational Expense';

  @override
  String get typeEmployeeAdvance => 'Employee Advance';

  @override
  String get accountCashDrawer => 'Main Cash Drawer';

  @override
  String get accountCashWallet => 'Electronic Wallet';

  @override
  String get accountFawryMachine => 'POS Machine';

  @override
  String get accountOther => 'Other Asset / Account';

  @override
  String get categoryRent => 'Shop Rent';

  @override
  String get categoryElectricity => 'Electricity & Utilities';

  @override
  String get categoryBuffet => 'Buffet & Supplies';

  @override
  String get categoryMaintenance => 'Maintenance';

  @override
  String get categoryOther => 'Other Expenses';

  @override
  String get quickAddNewMachine => '+ Add New Machine / Asset';

  @override
  String get machineName => 'Machine / Asset Name';

  @override
  String get machineType => 'Asset Type / Category';

  @override
  String get provider => 'Provider';

  @override
  String get openingBalance => 'Opening Balance (EGP)';

  @override
  String get currentBalance => 'Current Balance';

  @override
  String get saveMachine => 'Save Asset';

  @override
  String get operationType => 'Operation Type';

  @override
  String get sourceAccount => 'Source Machine / Wallet';

  @override
  String get destinationAccount => 'Destination Account / Drawer';

  @override
  String get grossAmount => 'Gross Amount (EGP)';

  @override
  String get commissionAmount => 'Commission (EGP)';

  @override
  String get netAmount => 'Net Amount (EGP)';

  @override
  String get customerName => 'Customer Name (Optional)';

  @override
  String get customerPhone => 'Customer Phone (Optional)';

  @override
  String get referenceNumber => 'Reference / Receipt No.';

  @override
  String get expenseCategory => 'Expense Category';

  @override
  String get employeeName => 'Employee Name';

  @override
  String get notes => 'Notes';

  @override
  String get submitTransaction => 'Submit Transaction';

  @override
  String get quickPresets => 'Quick Amount Presets';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get confirm => 'Confirm';

  @override
  String get retry => 'Retry';

  @override
  String get filter => 'Filter';

  @override
  String get all => 'All';

  @override
  String get appLanguage => 'App Language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get cancelTransaction => 'Cancel Transaction';

  @override
  String get cancelReason => 'Reason for cancellation';

  @override
  String get noTransactions => 'No transactions recorded';

  @override
  String get noAccounts => 'No machines or accounts added';

  @override
  String get requiredField => 'This field is required';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInSubtitle =>
      'Sign in to manage your mobile shop POS & accounts';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign In';

  @override
  String get registerStorePrompt => 'Want to register a new store? ';

  @override
  String get registerAsManager => 'Register as Manager';

  @override
  String get invalidCredentials => 'Invalid username or password';

  @override
  String get connectionResetError =>
      'Could not connect to main server. Please try again.';

  @override
  String get financialReportsTitle => 'Financial Reports & Analytics';

  @override
  String get loadingReports => 'Loading financial reports...';

  @override
  String get reportPeriod => 'Report period';

  @override
  String get selectReportPeriod => 'Choose dates';

  @override
  String reportDateRange(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String get periodSummary => 'Selected period summary';

  @override
  String get reportTotalTransactions => 'Total transactions';

  @override
  String get reportTotalDays => 'Days in period';

  @override
  String get dailyBreakdown => 'Daily breakdown';

  @override
  String get totalEmployeeAdvances => 'Employee advances';

  @override
  String get noDailyBreakdown => 'No daily data for this period';

  @override
  String get noDailyBreakdownMessage => 'Try selecting a different date range.';

  @override
  String get noChannelTransactionsForPeriod =>
      'No channel transactions in the selected period.';

  @override
  String get grossVolume => 'Gross Volume';

  @override
  String get commissions => 'Commissions';

  @override
  String get expenses => 'Expenses';

  @override
  String get netProfit => 'Net Profit';

  @override
  String get channelStatistics => 'Channel Statistics';

  @override
  String get noChannelTransactions => 'No Channel Transactions';

  @override
  String get noChannelTransactionsMsg =>
      'No store channel transactions recorded for today.';

  @override
  String get transactionsCount => 'Transactions';

  @override
  String get gross => 'Gross';

  @override
  String get commission => 'Commission';

  @override
  String get netProfitTrend => 'Net Profit Trend';

  @override
  String get netProfitTrendSubtitle =>
      'Daily net profit breakdown from backend summary';

  @override
  String get noBreakdownData => 'No Breakdown Points';

  @override
  String get noBreakdownDataMsg =>
      'No daily profit trend data available for this period.';

  @override
  String get dailyRegisterClosing => 'Daily Register Closing';

  @override
  String get loadingShiftClosing =>
      'Loading shift closing preview & history...';

  @override
  String get confirmShiftClosing => 'Confirm Shift Closing';

  @override
  String confirmShiftClosingBody(
    String expected,
    String actual,
    String variance,
  ) {
    return 'System Expected Cash: $expected\nActual Cash Counted: $actual\nVariance/Discrepancy: $variance\n\nFinalize register closing?';
  }

  @override
  String get shiftClosingSuccess => 'Shift closing submitted successfully!';

  @override
  String get dailyExpectedCash => 'Daily Expected Cash';

  @override
  String get accountsMovementSummary => 'Accounts Movement Summary';

  @override
  String accountMovementDetails(String opening, String cashIn, String cashOut) {
    return 'Opening: $opening • In: +$cashIn • Out: -$cashOut';
  }

  @override
  String get expected => 'Expected';

  @override
  String get physicalCashCount => 'Physical Cash Count & Reconciliation';

  @override
  String get actualCashCounted => 'Actual Physical Cash Counted (EGP)';

  @override
  String get closingNotes => 'Closing Notes / Shift Comments';

  @override
  String get closingNotesHint =>
      'Optional notes regarding shift variance or handover';

  @override
  String get varianceDiscrepancy => 'Variance / Discrepancy:';

  @override
  String get submitRegisterClosing => 'Submit Register Closing';

  @override
  String get shiftClosingHistory => 'Shift Closing History';

  @override
  String get noShiftHistory => 'No previous shift closings recorded yet.';

  @override
  String shiftHistoryDetails(String closedBy, String expected, String actual) {
    return 'Closed by $closedBy • Expected: $expected • Actual: $actual';
  }

  @override
  String get loadingDashboard => 'Loading live shop dashboard...';

  @override
  String get cashDrawerLiveBalance => 'Cash Drawer Live Balance';

  @override
  String get todayGross => 'Today Gross';

  @override
  String get viewAll => 'View All';

  @override
  String get noRecentTransactions => 'No recent transactions recorded today.';

  @override
  String get transactionHistory => 'Transaction History';

  @override
  String get loadingTransactionHistory => 'Loading transaction history...';

  @override
  String get noTransactionsTitle => 'No Transactions';

  @override
  String get noTransactionsMsg =>
      'Start recording daily sales, expenses, and supplier payouts.';

  @override
  String get newEntry => 'New Entry';

  @override
  String get transactionDetails => 'Transaction Details';

  @override
  String get targetAccount => 'Target Account';

  @override
  String get treasuryImpact => 'Treasury Impact';

  @override
  String get incomeSale => 'INCOME / SALE';

  @override
  String get accountType => 'Account Type';

  @override
  String get currentLiveBalance => 'Current Live Balance';

  @override
  String get activeStatus => 'Active';

  @override
  String get inactiveStatus => 'Inactive';

  @override
  String get typeLabel => 'Type';

  @override
  String get providerLabel => 'Provider';

  @override
  String get addShopAccount => 'Add New Shop Account';

  @override
  String get accountNameHint => 'e.g. Main Cash Drawer, VF Wallet 010...';
}
