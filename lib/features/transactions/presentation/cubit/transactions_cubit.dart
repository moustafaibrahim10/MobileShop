import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/error_handler.dart';
import '../../domain/entities/shop_transaction.dart';
import '../../domain/entities/transaction_type.dart';
import '../../domain/usecases/cancel_transaction.dart';
import '../../domain/usecases/create_fawry_cash_out.dart';
import '../../domain/usecases/create_transaction.dart';
import '../../domain/usecases/get_transactions.dart';
import '../../domain/usecases/get_transaction_details.dart';
import '../../domain/repositories/transactions_repository.dart';
import 'transactions_state.dart';

class TransactionsCubit extends Cubit<TransactionsState> {
  static const int _pageSize = 50;

  final GetTransactions getTransactions;
  final GetTransactionDetails getTransactionDetails;
  final CreateTransaction createTransaction;
  final CreateFawryCashOut? createFawryCashOut;
  final CancelTransaction cancelTransaction;
  final TransactionsRepository repository;
  int _currentPage = 0;

  TransactionsCubit({
    required this.getTransactions,
    required this.getTransactionDetails,
    required this.createTransaction,
    this.createFawryCashOut,
    required this.cancelTransaction,
    required this.repository,
  }) : super(TransactionsInitial());

  Future<void> loadTransactions({bool isSilent = false}) async {
    if (!isSilent && state is! TransactionsLoaded && state is! TransactionsEmpty) {
      emit(TransactionsLoading());
    }
    try {
      final page = await getTransactions(pageNumber: 1, pageSize: _pageSize);
      _currentPage = 1;
      if (page.transactions.isEmpty) {
        emit(TransactionsEmpty());
      } else {
        emit(TransactionsLoaded(
          page.transactions,
          hasMore: page.hasMore,
        ));
      }
    } catch (e) {
      if (!isSilent) {
        final msg = e is Failure ? e.message : e.toString();
        emit(TransactionsError(msg));
      }
    }
  }

  Future<void> loadMoreTransactions() async {
    final currentState = state;
    if (currentState is! TransactionsLoaded ||
        !currentState.hasMore ||
        currentState.isLoadingMore) {
      return;
    }

    emit(currentState.copyWith(
      isLoadingMore: true,
      clearLoadMoreError: true,
    ));
    try {
      final nextPage = _currentPage + 1;
      final page = await getTransactions(
        pageNumber: nextPage,
        pageSize: _pageSize,
      );
      final existingIds = currentState.transactions.map((tx) => tx.id).toSet();
      final newTransactions = page.transactions
          .where((tx) => existingIds.add(tx.id))
          .toList();
      _currentPage = nextPage;
      emit(TransactionsLoaded(
        [...currentState.transactions, ...newTransactions],
        hasMore: page.hasMore && newTransactions.isNotEmpty,
      ));
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      emit(currentState.copyWith(
        isLoadingMore: false,
        loadMoreError: msg,
      ));
    }
  }

  Future<ShopTransaction> loadTransactionDetails(String transactionId) async {
    try {
      return await getTransactionDetails(transactionId);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  Future<void> submitTransaction({
    required TransactionType type,
    String? drawerAccountId,
    String? shopAssetAccountId,
    required double grossAmount,
    double? commissionAmount,
    double? netAmount,
    String? customerPhoneNumber,
    String? customerName,
    String? referenceTransactionNumber,
    int? expenseCategory,
    String? employeeName,
    String? notes,
  }) async {
    try {
      emit(TransactionsLoading());
      await createTransaction(
        type: type,
        drawerAccountId: drawerAccountId,
        shopAssetAccountId: shopAssetAccountId,
        grossAmount: grossAmount,
        commissionAmount: commissionAmount,
        netAmount: netAmount,
        customerPhoneNumber: customerPhoneNumber,
        customerName: customerName,
        referenceTransactionNumber: referenceTransactionNumber,
        expenseCategory: expenseCategory,
        employeeName: employeeName,
        notes: notes,
      );
      emit(const TransactionOperationSuccess('Transaction recorded successfully'));
      await loadTransactions(isSilent: true);
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      emit(TransactionsError(msg));
    }
  }

  Future<void> submitFawryCashOut({
    required String fawryMachineAccountId,
    required String drawerAccountId,
    required double grossAmount,
    required double commissionAmount,
    String? referenceTransactionNumber,
    String? customerName,
    String? notes,
  }) async {
    try {
      emit(TransactionsLoading());
      if (createFawryCashOut != null) {
        await createFawryCashOut!(
          fawryMachineAccountId: fawryMachineAccountId,
          drawerAccountId: drawerAccountId,
          grossAmount: grossAmount,
          commissionAmount: commissionAmount,
          referenceTransactionNumber: referenceTransactionNumber,
          customerName: customerName,
          notes: notes,
        );
      }
      emit(const TransactionOperationSuccess('Fawry Visa Cash-out recorded successfully'));
      await loadTransactions(isSilent: true);
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      emit(TransactionsError(msg));
    }
  }

  Future<void> cancelTransactionItem({
    required String transactionId,
    required String reason,
  }) async {
    try {
      emit(TransactionsLoading());
      await cancelTransaction(
        transactionId: transactionId,
        reason: reason,
      );
      emit(const TransactionOperationSuccess('Transaction cancelled & reversed successfully'));
      await loadTransactions(isSilent: true);
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      emit(TransactionsError(msg));
    }
  }

  Future<void> submitDrawerIncome({
    String? drawerAccountId,
    required double amount,
    String? notes,
  }) async {
    try {
      emit(TransactionsLoading());
      await repository.createDrawerIncome(
        drawerAccountId: drawerAccountId,
        amount: amount,
        notes: notes,
      );
      emit(const TransactionOperationSuccess('Drawer income added successfully'));
      await loadTransactions(isSilent: true);
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      emit(TransactionsError(msg));
    }
  }

  Future<void> submitRechargeAsset({
    required String shopAssetAccountId,
    required double amount,
    required bool paidFromDrawer,
    String? drawerAccountId,
    String? referenceNumber,
    String? notes,
  }) async {
    try {
      emit(TransactionsLoading());
      await repository.rechargeAsset(
        shopAssetAccountId: shopAssetAccountId,
        amount: amount,
        paidFromDrawer: paidFromDrawer,
        drawerAccountId: drawerAccountId,
        referenceNumber: referenceNumber,
        notes: notes,
      );
      emit(const TransactionOperationSuccess('Asset recharged successfully'));
      await loadTransactions(isSilent: true);
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      emit(TransactionsError(msg));
    }
  }
}
