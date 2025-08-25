import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:noise_map/models/filter_model.dart';
import 'package:noise_map/models/tag_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FilterProvider with ChangeNotifier {
  final FilterModel _filter = FilterModel();
  late SharedPreferences _prefs;

  FilterModel get filter => _filter;

  set showOnlyMyRecordings(bool showOnlyMyRecordings) {
    _filter.showOnlyMyRecordings = showOnlyMyRecordings;
    _saveState();
  }

  set dateRange(DateRangeEnum dateRange) {
    _filter.dateRange = dateRange;
    _saveState();
  }

  set timeOfDayRange(TimeOfDayRangeEnum timeOfDayRange) {
    _filter.timeOfDayRange = timeOfDayRange;
    _saveState();
  }

  set tag(TagEnum tag) {
    _filter.tag = tag;
    _saveState();
  }

  void toggleShowOnlyMyRecordings() {
    _filter.showOnlyMyRecordings = !_filter.showOnlyMyRecordings;
    _saveState();
  }

  Future<void> loadState() async {
    _prefs = await SharedPreferences.getInstance();

    _filter.showOnlyMyRecordings =
        _prefs.getBool('showOnlyMyRecordings') ?? false;

    _filter.dateRange = _prefs.getString('timeRange') == null
        ? DateRangeEnum.allTime
        : DateRangeEnum.values.firstWhere((DateRangeEnum element) =>
            element.toString() == _prefs.getString('timeRange'));

    _filter.timeOfDayRange = _prefs.getString('timeOfDayRange') == null
        ? TimeOfDayRangeEnum.wholeDay
        : TimeOfDayRangeEnum.values.firstWhere((TimeOfDayRangeEnum element) =>
            element.toString() == _prefs.getString('timeOfDayRange'));

    _filter.tag = _prefs.getString('filterTag') == null
        ? TagEnum.any
        : TagEnum.values.firstWhere((TagEnum element) =>
            element.toString() == _prefs.getString('filterTag'));

    notifyListeners();
  }

  Future<void> _saveState() async {
    await _prefs.setBool('showOnlyMyRecordings', _filter.showOnlyMyRecordings);
    await _prefs.setString('timeRange', _filter.dateRange.toString());
    await _prefs.setString('timeOfDayRange', _filter.timeOfDayRange.toString());
    await _prefs.setString('filterTag', _filter.tag.toString());
    notifyListeners();
  }

  void resetFilter() {
    _filter.showOnlyMyRecordings = false;
    _filter.dateRange = DateRangeEnum.allTime;
    _filter.timeOfDayRange = TimeOfDayRangeEnum.wholeDay;
    _filter.tag = TagEnum.any;
    _saveState();
  }
}
