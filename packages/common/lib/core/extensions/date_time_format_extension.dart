import 'package:intl/intl.dart';

extension DateTimeFormatExtension on DateTime {
  String toThaiFullDate() {
    return DateFormat('EEEE d MMMM yyyy', 'th_TH').format(this);
  }

  String toThaiDateTimeRow() {
    final date = DateFormat('d MMM yyyy', 'th_TH').format(this);
    final time = DateFormat('HH:mm').format(this);
    return '$date $time น.';
  }
}
