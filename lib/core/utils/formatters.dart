import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatTime(DateTime time) {
    return DateFormat('hh:mm a').format(time);
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy • hh:mm a').format(dateTime);
  }

  static String formatIsoDateTime(String? isoString) {
    if (isoString == null || isoString.trim().isEmpty) return '';
    try {
      final parsed = DateTime.parse(isoString.trim()).toLocal();
      return DateFormat('yyyy/MM/dd • hh:mm a').format(parsed);
    } catch (_) {
      return isoString;
    }
  }

  static String formatCurrency(double amount, {String symbol = 'EGP'}) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return '${formatter.format(amount)} $symbol';
  }
}
