import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TabProvider extends ChangeNotifier {
  int _currentIndex = 0;
  late SharedPreferences _prefs;

  int get currentIndex => _currentIndex;

  set currentIndex(int currentIndex) {
    _currentIndex = currentIndex;
    _saveState();
  }

  Future<void> loadState() async {
    _prefs = await SharedPreferences.getInstance();
    _currentIndex = _prefs.getInt('currentIndex') ?? 0;
    notifyListeners();
  }

  // save state
  Future<void> _saveState() async {
    await _prefs.setInt('currentIndex', _currentIndex);
    notifyListeners();
  }
}
