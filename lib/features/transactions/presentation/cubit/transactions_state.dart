import 'package:equatable/equatable.dart';
import '../../domain/entities/shop_transaction.dart';

abstract class TransactionsState extends Equatable {
  const TransactionsState();

  @override
  List<Object?> get props => [];
}

class TransactionsInitial extends TransactionsState {}

class TransactionsLoading extends TransactionsState {}

class TransactionsLoaded extends TransactionsState {
  final List<ShopTransaction> transactions;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  const TransactionsLoaded(
    this.transactions, {
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  TransactionsLoaded copyWith({
    bool? hasMore,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return TransactionsLoaded(
      transactions,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : loadMoreError ?? this.loadMoreError,
    );
  }

  @override
  List<Object?> get props => [
        transactions,
        hasMore,
        isLoadingMore,
        loadMoreError,
      ];
}

class TransactionsEmpty extends TransactionsState {}

class TransactionsError extends TransactionsState {
  final String message;

  const TransactionsError(this.message);

  @override
  List<Object?> get props => [message];
}

class TransactionOperationSuccess extends TransactionsState {
  final String message;

  const TransactionOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}
