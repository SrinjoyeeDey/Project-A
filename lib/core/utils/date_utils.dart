import 'package:intl/intl.dart';

/// Date formatting and age calculation helpers.
class AppDateUtils {
  AppDateUtils._();

  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }

  static String calculateAgeLabel(DateTime dob, {DateTime? reference}) {
    final now = reference ?? DateTime.now();
    if (dob.isAfter(now)) return '0 months';

    int years = now.year - dob.year;
    int months = now.month - dob.month;
    if (now.day < dob.day) {
      months -= 1;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    if (years == 0) {
      return '$months ${months == 1 ? 'month' : 'months'}';
    }
    if (years < 5 && months > 0) {
      return '$years ${years == 1 ? 'yr' : 'yrs'} $months mo';
    }
    return '$years ${years == 1 ? 'year' : 'years'}';
  }
}
