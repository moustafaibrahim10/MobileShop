extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

extension DoubleExtension on double {
  String toCurrencyString({String symbol = 'EGP'}) {
    final formatted = toStringAsFixed(2);
    return '$formatted $symbol';
  }
}
