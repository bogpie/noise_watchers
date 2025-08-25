import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension DateTimeExtension on DateTime {
  static DateTime fromTimeOfDay(TimeOfDay time) {
    return DateTime(2023, 1, 1, time.hour, time.minute);
  }
}

extension TimeOfDayExtension on TimeOfDay {
  static String format(TimeOfDay time) {
    final dateTime = DateTimeExtension.fromTimeOfDay(time);
    final DateFormat formatter = DateFormat('hh:mm a');
    return formatter.format(dateTime);
  }
}

extension StringExtension on String {
  String toUpperCamelCase() {
    return split('_')
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
