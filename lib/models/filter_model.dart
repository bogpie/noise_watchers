import 'package:noise_map/models/tag_model.dart';

enum TimeOfDayRangeEnum {
  wholeDay,
  morning,
  afternoon,
  evening,
  night,
}

extension HourOfDayExtension on TimeOfDayRangeEnum {
  String toStringReadable() {
    switch (this) {
      case TimeOfDayRangeEnum.wholeDay:
        return 'Whole day';
      case TimeOfDayRangeEnum.morning:
        return 'Morning';
      case TimeOfDayRangeEnum.afternoon:
        return 'Afternoon';
      case TimeOfDayRangeEnum.evening:
        return 'Evening';
      case TimeOfDayRangeEnum.night:
        return 'Night';
      default:
        return 'Whole day';
    }
  }
}

enum DateRangeEnum {
  allTime,
  pastDay,
  pastWeek,
  pastMonth,
}

extension DateRangeExtension on DateRangeEnum {
  String toStringReadable() {
    switch (this) {
      case DateRangeEnum.allTime:
        return 'All time';
      case DateRangeEnum.pastDay:
        return 'Past day';
      case DateRangeEnum.pastWeek:
        return 'Past week';
      case DateRangeEnum.pastMonth:
        return 'Past month';
      default:
        return 'All time';
    }
  }
}

class FilterModel {
  bool showOnlyMyRecordings;
  DateRangeEnum dateRange;
  TimeOfDayRangeEnum timeOfDayRange;
  TagEnum tag;

  FilterModel({
    this.showOnlyMyRecordings = false,
    this.dateRange = DateRangeEnum.allTime,
    this.timeOfDayRange = TimeOfDayRangeEnum.wholeDay,
    this.tag = TagEnum.any,
  });
}