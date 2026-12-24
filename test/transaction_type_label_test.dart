import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flow/features/accounts/domain/entities/account.dart';
import 'package:flow/features/accounts/presentation/cubit/accounts_state.dart';
import 'package:flow/features/transactions/domain/entities/shop_transaction.dart';
import 'package:flow/features/transactions/domain/entities/transaction_type.dart';
import 'package:flow/features/transactions/presentation/utils/transaction_type_label.dart';
import 'package:flow/l10n/app_localizations.dart';

void main() {
  late AppLocalizations english;
  late AppLocalizations arabic;

  setUpAll(() async {
    english = await AppLocalizations.delegate.load(const Locale('en'));
    arabic = await AppLocalizations.delegate.load(const Locale('ar'));
  });

  test(
    'uses the wallet name provider and formats it for the selected language',
    () {
      const account = Account(
        id: 'wallet-1',
        shopId: 'shop-1',
        name: 'Etisalat Cash wallet',
        type: 'Vodafone',
        provider: 'Vodafone',
        currentBalance: 0,
        openingBalance: 0,
        isActive: true,
        createdAtUtc: '',
      );
      const transaction = ShopTransaction(
        id: 'transaction-1',
        type: TransactionType.vodafoneWithdrawal,
        shopAssetAccountId: 'wallet-1',
        grossAmount: 100,
        netAmount: 100,
        createdAtUtc: '',
      );
      const accountsState = AccountsLoaded([account]);

      expect(
        localizedCashTransactionTypeName(
          transaction: transaction,
          l10n: english,
          isArabic: false,
          accountsState: accountsState,
        ),
        'Etisalat Cash Withdrawal',
      );
      expect(
        localizedCashTransactionTypeName(
          transaction: transaction,
          l10n: arabic,
          isArabic: true,
          accountsState: accountsState,
        ),
        'سحب اتصالات كاش',
      );
    },
  );

  test(
    'uses the provider in account movements when the account is unavailable',
    () {
      const transaction = ShopTransaction(
        id: 'transaction-2',
        type: TransactionType.vodafoneTransferExtra,
        grossAmount: 100,
        netAmount: 100,
        createdAtUtc: '',
        movements: [
          TransactionMovement(accountName: 'محفظة اورانج', amount: -100),
        ],
      );

      expect(
        localizedCashTransactionTypeName(
          transaction: transaction,
          l10n: english,
          isArabic: false,
          accountsState: AccountsInitial(),
        ),
        'Orange Cash Transfer',
      );
    },
  );

  test('labels bill payments with the linked POS machine name', () {
    const account = Account(
      id: 'aman-1',
      shopId: 'shop-1',
      name: 'Aman POS',
      type: 'Aman',
      provider: 'Aman',
      currentBalance: 0,
      openingBalance: 0,
      isActive: true,
      createdAtUtc: '',
    );
    const transaction = ShopTransaction(
      id: 'transaction-3',
      type: TransactionType.fawryBill,
      shopAssetAccountId: 'aman-1',
      grossAmount: 100,
      netAmount: 100,
      createdAtUtc: '',
    );
    const accountsState = AccountsLoaded([account]);

    expect(
      localizedBillPaymentNameForTransaction(
        transaction: transaction,
        l10n: english,
        isArabic: false,
        accountsState: accountsState,
      ),
      'Aman POS Bill Payment',
    );
    expect(
      localizedBillPaymentNameForTransaction(
        transaction: transaction,
        l10n: arabic,
        isArabic: true,
        accountsState: accountsState,
      ),
      'دفع فاتورة Aman POS',
    );
  });

  test('uses the machine name from transaction movements as a fallback', () {
    const transaction = ShopTransaction(
      id: 'transaction-4',
      type: TransactionType.fawryBill,
      grossAmount: 100,
      netAmount: 100,
      createdAtUtc: '',
      movements: [TransactionMovement(accountName: 'Aman POS 2', amount: -100)],
    );

    expect(
      localizedBillPaymentNameForTransaction(
        transaction: transaction,
        l10n: english,
        isArabic: false,
        accountsState: AccountsInitial(),
      ),
      'Aman POS 2 Bill Payment',
    );
  });
}
