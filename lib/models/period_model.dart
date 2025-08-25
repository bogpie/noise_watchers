import 'package:flutter/material.dart';

class Period {
  final String name;
  final TimeOfDay startTime;
  final TimeOfDay endTime;

  Period({
    required this.name,
    required this.startTime,
    required this.endTime,
  });

  static String getPeriodNameFromDateTime(DateTime dateTime) {
    final int hour = dateTime.hour;
    if (hour >= periods[PeriodEnum.morning.index].startTime.hour &&
        hour < periods[PeriodEnum.morning.index].endTime.hour) {
      return 'morning';
    } else if (hour >= periods[PeriodEnum.afternoon.index].startTime.hour &&
        hour < periods[PeriodEnum.afternoon.index].endTime.hour) {
      return 'afternoon';
    } else if (hour >= periods[PeriodEnum.evening.index].startTime.hour &&
        hour < periods[PeriodEnum.evening.index].endTime.hour) {
      return 'evening';
    } else {
      return 'night';
    }
  }
}

final List<Period> periods = [
  Period(
    name: 'Morning',
    startTime: const TimeOfDay(hour: 6, minute: 0),
    endTime: const TimeOfDay(hour: 11, minute: 59),
  ),
  Period(
    name: 'Afternoon',
    startTime: const TimeOfDay(hour: 12, minute: 0),
    endTime: const TimeOfDay(hour: 17, minute: 59),
  ),
  Period(
    name: 'Evening',
    startTime: const TimeOfDay(hour: 18, minute: 0),
    endTime: const TimeOfDay(hour: 23, minute: 59),
  ),
  Period(
    name: 'Night',
    startTime: const TimeOfDay(hour: 0, minute: 0),
    endTime: const TimeOfDay(hour: 5, minute: 59),
  ),
];

enum PeriodEnum {
  morning,
  afternoon,
  evening,
  night,
}
