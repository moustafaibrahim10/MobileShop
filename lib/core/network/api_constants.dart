class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://ledger.runasp.net/api/v1';
  static const String login = '/auth/login';
  static const String register = '/auth/register-shop';
  static const String users = '/users';
  static const String me = '/auth/me';

  // Accounts
  static const String accounts = '/accounts';

  // Transactions
  static const String transactions = '/transactions';
  static const String drawerIncome = '/transactions/drawer-income';
  static const String rechargeAsset = '/transactions/recharge-asset';
  static const String walletTransactionsSearch = '/wallet-transactions/search';

  // Daily Closing
  static const String dailyClosingPreview = '/daily-closing/preview';
  static const String dailyClosing = '/daily-closing';
  static const String dailyClosingHistory = '/daily-closing/history';

  // Reports
  static const String reportsDaily = '/reports/daily';
  static const String reportsSummary = '/reports/periodic';

  // Maintenance
  static const String purgeData = '/maintenance/purge-data';
  static const String maintenanceSecret = 'ShopLedger_Default_Maintenance_Secret_2026_Key!';

  static const int receiveTimeout = 30000;
  static const int connectionTimeout = 30000;
}
