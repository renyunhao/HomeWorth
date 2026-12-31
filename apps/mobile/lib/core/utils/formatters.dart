import 'package:intl/intl.dart';

final DateFormat _dateTimeFormat = DateFormat('yyyy-MM-dd HH:mm');
final DateFormat _monthDayTimeFormat = DateFormat('MM-dd HH:mm');

String formatDateTime(DateTime? value) {
  if (value == null) {
    return '-';
  }
  return _dateTimeFormat.format(value.toLocal());
}

String formatShortDateTime(DateTime? value) {
  if (value == null) {
    return '-';
  }
  return _monthDayTimeFormat.format(value.toLocal());
}

String formatBalance(int amount) => '$amount 家分';

String formatSignedAmount(int amount) => amount > 0 ? '+$amount' : '$amount';