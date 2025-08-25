import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/tag_model.dart';

// Class for managing the selected tag for a new recording
class RecordTagProvider with ChangeNotifier {
  TagEnum _tag = TagEnum.any;
  late SharedPreferences _prefs;

  TagEnum get tag => _tag;

  set tag(TagEnum passedTag) {
    _tag = passedTag;
    _saveState();
  }

  void resetTag() {
    tag = TagEnum.any;
    _saveState();
  }

  void toggleTag(TagEnum tag) {
    if (_tag != TagEnum.any) {
      resetTag();
    }

    _saveState();
  }

  Future<void> loadState() async {
    _prefs = await SharedPreferences.getInstance();

    tag = _prefs.getString('recordTag') == null
        ? TagEnum.any
        : TagEnum.values.firstWhere(
            (TagEnum element) =>
                element.toStringReadable() == _prefs.getString('recordTag'),
          );

    notifyListeners();
  }

  void _saveState() {
    _prefs.setString('recordTag', _tag.toStringReadable());
    notifyListeners();
  }
}
