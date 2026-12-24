import '../../../../l10n/app_localizations.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../../accounts/presentation/cubit/accounts_state.dart';
import '../../domain/entities/shop_transaction.dart';
import '../../domain/entities/transaction_type.dart';

String? localizedCashTransactionTypeName({
  required ShopTransaction transaction,
  required AppLocalizations l10n,
  required bool isArabic,
  required AccountsState accountsState,
}) {
  final isWithdrawal = transaction.type == TransactionType.vodafoneWithdrawal;
  final isTransfer = transaction.type == TransactionType.vodafoneTransferExtra;
  if (!isWithdrawal && !isTransfer) return null;

  final assetAccount = _assetAccountForTransaction(transaction, accountsState);
  final provider = _providerFromSources([
    assetAccount?.name,
    ...transaction.movements.map((movement) => movement.accountName),
    assetAccount?.provider,
  ]);
  if (provider == null) {
    return isWithdrawal
        ? l10n.typeVodafoneWithdrawal
        : l10n.typeVodafoneTransfer;
  }

  final providerName = switch (provider) {
    _WalletProvider.vodafone => isArabic ? 'فودافون' : 'Vodafone',
    _WalletProvider.etisalat => isArabic ? 'اتصالات' : 'Etisalat',
    _WalletProvider.orange => isArabic ? 'أورنج' : 'Orange',
    _WalletProvider.we => isArabic ? 'وي' : 'WE',
  };

  return isWithdrawal
      ? l10n.cashWithdrawalByProvider(providerName)
      : l10n.cashTransferByProvider(providerName);
}

String? localizedBillPaymentNameForTransaction({
  required ShopTransaction transaction,
  required AppLocalizations l10n,
  required bool isArabic,
  required AccountsState accountsState,
}) {
  if (transaction.type != TransactionType.fawryBill) return null;

  final assetAccount = _assetAccountForTransaction(transaction, accountsState);
  final machine = _billPaymentMachineFromSources([
    assetAccount?.name,
    assetAccount?.type,
    ...transaction.movements.map((movement) => movement.accountName),
    assetAccount?.provider,
  ]);
  return _localizedBillPaymentName(machine, l10n, isArabic);
}

String localizedBillPaymentNameForAccount({
  required Account? assetAccount,
  required AppLocalizations l10n,
  required bool isArabic,
}) {
  final machine = _billPaymentMachineFromSources([
    assetAccount?.name,
    assetAccount?.type,
    assetAccount?.provider,
  ]);
  return _localizedBillPaymentName(machine, l10n, isArabic);
}

String _localizedBillPaymentName(
  String? machine,
  AppLocalizations l10n,
  bool isArabic,
) {
  if (machine == null) return l10n.typeFawryBill;
  final localizedMachine = switch (machine) {
    'fawry' => isArabic ? 'فوري' : 'Fawry',
    'aman' => isArabic ? 'أمان' : 'Aman',
    _ => machine,
  };
  return l10n.billPaymentByMachine(localizedMachine);
}

Account? _assetAccountForTransaction(
  ShopTransaction transaction,
  AccountsState accountsState,
) {
  if (accountsState is! AccountsLoaded ||
      transaction.shopAssetAccountId == null) {
    return null;
  }
  for (final account in accountsState.accounts) {
    if (account.id == transaction.shopAssetAccountId) return account;
  }
  return null;
}

String? _billPaymentMachineFromSources(List<String?> sources) {
  String? firstAvailable;
  for (final source in sources) {
    final machine = source?.trim();
    if (machine == null || machine.isEmpty) continue;
    final normalized = machine.toLowerCase();
    firstAvailable ??= machine;
    if (normalized.contains('fawry') || normalized.contains('فوري')) {
      return machine;
    }
    if (normalized.contains('aman') || normalized.contains('أمان')) {
      return machine;
    }
  }
  return firstAvailable;
}

_WalletProvider? _providerFromSources(List<String?> sources) {
  for (final source in sources) {
    final normalized = source?.trim().toLowerCase() ?? '';
    if (normalized.isEmpty) continue;

    if (normalized.contains('vodafone') || normalized.contains('فودافون')) {
      return _WalletProvider.vodafone;
    }
    if (normalized.contains('etisalat') ||
        normalized.contains('اتصالات') ||
        normalized.contains('إتصالات') ||
        normalized.contains('e&')) {
      return _WalletProvider.etisalat;
    }
    if (normalized.contains('orange') ||
        normalized.contains('اورنج') ||
        normalized.contains('أورنج') ||
        normalized.contains('اورانج') ||
        normalized.contains('أورانج')) {
      return _WalletProvider.orange;
    }
    if (normalized.contains('telecom egypt') ||
        normalized.contains('te egypt') ||
        normalized.contains('وي كاش') ||
        normalized == 'وي' ||
        RegExp(r'(^|[\s_-])we([\s_-]|$)').hasMatch(normalized)) {
      return _WalletProvider.we;
    }
  }
  return null;
}

enum _WalletProvider { vodafone, etisalat, orange, we }
