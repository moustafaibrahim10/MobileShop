class TransactionRequest {
  final String title;
  final String category;
  final double amount;
  final bool isIncome;
  final String accountId;
  final String? notes;

  const TransactionRequest({
    required this.title,
    required this.category,
    required this.amount,
    required this.isIncome,
    required this.accountId,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'category': category,
      'amount': amount,
      'isIncome': isIncome,
      'accountId': accountId,
      'notes': notes,
    };
  }
}
