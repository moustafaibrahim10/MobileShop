import 'package:equatable/equatable.dart';
import 'shop_transaction.dart';

class TransactionsPage extends Equatable {
  final List<ShopTransaction> transactions;
  final bool hasMore;

  const TransactionsPage({required this.transactions, required this.hasMore});

  @override
  List<Object?> get props => [transactions, hasMore];
}
