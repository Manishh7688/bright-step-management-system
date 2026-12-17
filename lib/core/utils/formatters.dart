import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _inrDecimalFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final DateFormat _shortDate = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _timeOnly = DateFormat('hh:mm a');
  static final DateFormat _monthYear = DateFormat('MMM yyyy');

  static String inr(num amount, {bool showDecimals = false}) {
    return showDecimals
        ? _inrDecimalFormat.format(amount)
        : _inrFormat.format(amount);
  }

  static String inrCompact(num amount) {
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(2)}L';
    }
    if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return _inrFormat.format(amount);
  }

  static String date(DateTime date) => _shortDate.format(date);

  static String dateTime(DateTime date) => _dateTime.format(date);

  static String time(DateTime date) => _timeOnly.format(date);

  static String monthYear(DateTime date) => _monthYear.format(date);

  static String ageFromDob(DateTime dob) {
    final now = DateTime.now();
    int years = now.year - dob.year;
    int months = now.month - dob.month;
    if (now.day < dob.day) months--;
    if (months < 0) {
      years--;
      months += 12;
    }
    if (years <= 0) return '$months mos';
    if (months == 0) return '$years yrs';
    return '$years yrs $months mos';
  }
}
