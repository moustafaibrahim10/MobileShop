enum TransactionType {
  vodafoneWithdrawal,
  vodafoneTransferExtra,
  fawryBill,
  fawryCashOut,
  saleCash,
  expense,
  employeeAdvance,
  drawerIncome,
  rechargeAsset;

  static TransactionType fromString(String? val) {
    if (val == null) return TransactionType.saleCash;
    final normalized = val.trim().toLowerCase();
    switch (normalized) {
      case 'vodafonewithdrawal':
      case 'vfwithdrawal':
        return TransactionType.vodafoneWithdrawal;
      case 'vodafonetransferextra':
      case 'vodafonetransfer':
      case 'vftransferextra':
        return TransactionType.vodafoneTransferExtra;
      case 'fawrybill':
        return TransactionType.fawryBill;
      case 'fawrycashout':
      case 'fawrycardcashout':
        return TransactionType.fawryCashOut;
      case 'salecash':
      case 'sale':
        return TransactionType.saleCash;
      case 'expense':
        return TransactionType.expense;
      case 'employeeadvance':
      case 'advance':
        return TransactionType.employeeAdvance;
      case 'drawerincome':
        return TransactionType.drawerIncome;
      case 'rechargeasset':
        return TransactionType.rechargeAsset;
      default:
        return TransactionType.saleCash;
    }
  }

  String get backendValue {
    switch (this) {
      case TransactionType.vodafoneWithdrawal:
        return 'VodafoneWithdrawal';
      case TransactionType.vodafoneTransferExtra:
        return 'VodafoneTransferExtra';
      case TransactionType.fawryBill:
        return 'FawryBill';
      case TransactionType.fawryCashOut:
        return 'FawryCashOut';
      case TransactionType.saleCash:
        return 'SaleCash';
      case TransactionType.expense:
        return 'Expense';
      case TransactionType.employeeAdvance:
        return 'EmployeeAdvance';
      case TransactionType.drawerIncome:
        return 'DrawerIncome';
      case TransactionType.rechargeAsset:
        return 'RechargeAsset';
    }
  }

  String get displayName {
    switch (this) {
      case TransactionType.vodafoneWithdrawal:
        return 'Cash Withdrawal';
      case TransactionType.vodafoneTransferExtra:
        return 'Cash Transfer';
      case TransactionType.fawryBill:
        return 'Bill Payment';
      case TransactionType.fawryCashOut:
        return 'Fawry Card Cash Withdrawal';
      case TransactionType.saleCash:
        return 'Retail Cash Sale';
      case TransactionType.expense:
        return 'Operational Expense';
      case TransactionType.employeeAdvance:
        return 'Employee Cash Advance';
      case TransactionType.drawerIncome:
        return 'إيداع سيولة بالدرج';
      case TransactionType.rechargeAsset:
        return 'شحن محفظة / مكنة';
    }
  }

  bool get requiresAssetAccount {
    return this == TransactionType.vodafoneWithdrawal ||
        this == TransactionType.vodafoneTransferExtra ||
        this == TransactionType.fawryBill ||
        this == TransactionType.fawryCashOut ||
        this == TransactionType.rechargeAsset;
  }

  bool get requiresCustomer {
    return this == TransactionType.vodafoneWithdrawal ||
        this == TransactionType.vodafoneTransferExtra ||
        this == TransactionType.fawryCashOut;
  }

  bool get requiresExpenseCategory {
    return this == TransactionType.expense;
  }

  bool get requiresEmployeeName {
    return this == TransactionType.employeeAdvance;
  }

  double calculateNet({required double gross, required double commission}) {
    switch (this) {
      case TransactionType.vodafoneWithdrawal:
      case TransactionType.fawryCashOut:
        return gross - commission;
      case TransactionType.vodafoneTransferExtra:
      case TransactionType.fawryBill:
        return gross + commission;
      case TransactionType.saleCash:
      case TransactionType.expense:
      case TransactionType.employeeAdvance:
      case TransactionType.drawerIncome:
      case TransactionType.rechargeAsset:
        return gross;
    }
  }
}
