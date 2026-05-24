import 'package:intl/intl.dart';

extension DateTimeExtension on String {
  String dateTimeFormat(locale) {
    if (this.isNotEmpty) {
      DateTime dateTime = DateFormat("dd/MM/yyyy, HH:mm", 'en').parse(this);
      DateTime utcPlus3 = dateTime.add(const Duration(hours: 3));

      String date =
          DateFormat("dd MMM yyyy , hh:mm a", locale).format(utcPlus3);
      return date;
    } else {
      return '';
    }
  }
}
