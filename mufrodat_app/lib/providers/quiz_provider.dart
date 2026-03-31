import 'package:flutter/foundation.dart';

class QuizProvider with ChangeNotifier {
  String _selectedLevel = 'easy';

  String get selectedLevel => _selectedLevel;

  void setLevel(String level) {
    _selectedLevel = level;
    notifyListeners();
  }
}
