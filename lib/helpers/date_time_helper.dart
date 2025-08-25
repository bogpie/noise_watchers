import 'package:intl/intl.dart';

import '../models/filter_model.dart';

String getSelectedDateRangeText(DateRangeEnum dateRange) {
  final now = DateTime.now();
  final formatter = DateFormat('MM/dd/yyyy');

  switch (dateRange) {
    case DateRangeEnum.pastDay:
      final startDate = now.subtract(const Duration(days: 1));
      return '${formatter.format(startDate)} - ${formatter.format(now)}';
    case DateRangeEnum.pastWeek:
      final startDate = now.subtract(const Duration(days: 7));
      return '${formatter.format(startDate)} - ${formatter.format(now)}';
    case DateRangeEnum.pastMonth:
      final startDate = now.subtract(const Duration(days: 30));
      return '${formatter.format(startDate)} - ${formatter.format(now)}';
    case DateRangeEnum.allTime:
      return 'Up until ${formatter.format(now)}';
    default:
      return '';
  }
}

String getSelectedTimeOfDayRangeText(TimeOfDayRangeEnum timeOfDayRange) {
  switch (timeOfDayRange) {
    case TimeOfDayRangeEnum.morning:
      return '6:00 AM - 11:59 AM';
    case TimeOfDayRangeEnum.afternoon:
      return '12:00 PM - 5:59 PM';
    case TimeOfDayRangeEnum.evening:
      return '6:00 PM - 11:59 PM';
    case TimeOfDayRangeEnum.night:
      return '12:00 AM - 5:59 AM';
    case TimeOfDayRangeEnum.wholeDay:
      return '12:00 AM - 11:59 PM';
    default:
      return '12:00 AM - 11:59 PM';
  }
}

