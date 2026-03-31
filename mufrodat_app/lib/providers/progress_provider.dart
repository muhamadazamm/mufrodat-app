import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_progress.dart';
import '../services/notification_service.dart';

class ProgressProvider with ChangeNotifier {
  UserProgress _progress = UserProgress();
  bool _isLoading = true;
  bool _notificationsEnabled = true; // Default enabled
  int _reminderHour = 9;
  int _reminderMinute = 8;
  int _previousLevel = 1;
  int _previousWordsLearned = 0;

  UserProgress get progress => _progress;
  bool get isLoading => _isLoading;
  bool get notificationsEnabled => _notificationsEnabled;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;

  // Level system getters
  int get level => _progress.level;
  int get currentXp => _progress.currentXp;
  int get xpForNextLevel => _progress.xpForNextLevel;
  double get progressPercentage => _progress.progressPercentage;
  String get levelTitle => _progress.levelTitle;
  String get levelBadge => _progress.levelBadge;
  int get streakDays => _progress.streakDays;
  List<String> get bookmarkedWords => _progress.bookmarkedWords;
  Map<String, String> get wordNotes => _progress.wordNotes;

  Future<void> loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final progressJson = prefs.getString('user_progress');
      if (progressJson != null) {
        _progress = UserProgress.fromJson(json.decode(progressJson));
        _previousLevel = _progress.level;
        _previousWordsLearned = _progress.wordsLearned;
        _checkAndUpdateStreak();
      }
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _reminderHour = prefs.getInt('reminder_hour') ?? 9;
      _reminderMinute = prefs.getInt('reminder_minute') ?? 8;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading progress: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_progress', json.encode(_progress.toJson()));
    } catch (e) {
      debugPrint('Error saving progress: $e');
    }
  }

  void addXp(int xp, {String category = ''}) {
    int newTotalXp = _progress.totalXp + xp;
    int newLevel = (newTotalXp / 100).floor() + 1;
    int newCurrentXp = newTotalXp % 100;

    _progress = _progress.copyWith(
      totalXp: newTotalXp,
      currentXp: newCurrentXp,
      level: newLevel,
      lastStudyDate: DateTime.now(),
      categoryProgress: {
        ..._progress.categoryProgress,
        category: (_progress.categoryProgress[category] ?? 0) + xp,
      },
    );

    _checkAndUpdateStreak();
    
    // Check for level up
    if (newLevel > _previousLevel && _notificationsEnabled) {
      NotificationService().showLevelUpNotification(
        newLevel: newLevel,
        levelTitle: _progress.levelTitle,
        levelBadge: _progress.levelBadge,
      );
      _previousLevel = newLevel;
    }
    
    saveProgress();
    notifyListeners();
  }

  void markWordAsLearned(String wordKey, {String wordArab = '', String wordIndo = ''}) {
    _progress = _progress.copyWith(
      wordsLearned: _progress.wordsLearned + 1,
      lastStudyDate: DateTime.now(),
    );
    
    final newXp = 10;
    addXp(newXp);
    
    // Show notification for word learned
    if (_notificationsEnabled && wordArab.isNotEmpty) {
      NotificationService().showWordLearnedNotification(
        wordArab: wordArab,
        wordIndo: wordIndo,
        xpEarned: newXp,
      );
    }
    
    // Check for milestone (every 10 words)
    if (_progress.wordsLearned % 10 == 0 && _progress.wordsLearned != _previousWordsLearned && _notificationsEnabled) {
      NotificationService().showMilestoneNotification(
        wordsLearned: _progress.wordsLearned,
      );
      _previousWordsLearned = _progress.wordsLearned;
    }
    
    saveProgress();
    notifyListeners();
  }

  void completeQuiz({required int totalQuestions, required int correctCount}) {
    _progress = _progress.copyWith(
      quizzesCompleted: _progress.quizzesCompleted + 1,
      correctAnswers: _progress.correctAnswers + correctCount,
      lastStudyDate: DateTime.now(),
    );

    int xpEarned = correctCount * 5;
    bool isPerfectScore = correctCount == totalQuestions;
    
    if (isPerfectScore) {
      xpEarned += 20; // Bonus untuk perfect score
    }

    addXp(xpEarned);
    
    // Show notification for quiz completed
    if (_notificationsEnabled) {
      NotificationService().showQuizCompletedNotification(
        score: correctCount,
        totalQuestions: totalQuestions,
        xpEarned: xpEarned,
        isPerfectScore: isPerfectScore,
      );
    }
    
    saveProgress();
    notifyListeners();
  }

  bool isBookmarked(String wordKey) {
    return _progress.bookmarkedWords.contains(wordKey);
  }

  Future<void> toggleBookmark(String wordKey, {String wordArab = ''}) async {
    List<String> newBookmarks = List.from(_progress.bookmarkedWords);
    bool isAdding = !newBookmarks.contains(wordKey);
    
    if (isAdding) {
      newBookmarks.add(wordKey);
      addXp(2); // XP kecil untuk bookmark
    } else {
      newBookmarks.remove(wordKey);
    }

    _progress = _progress.copyWith(bookmarkedWords: newBookmarks);
    await saveProgress();
    
    // Show notification for bookmark
    if (_notificationsEnabled && wordArab.isNotEmpty) {
      NotificationService().showBookmarkNotification(
        wordArab: wordArab,
        isAdding: isAdding,
      );
    }
    
    notifyListeners();
  }

  Future<void> toggleFavorite(String wordKey, {String wordArab = ''}) async {
    // This method is for compatibility with KamusProvider's favorite system
    // Notifications for favorites are handled in KamusProvider
  }

  String? getNote(String wordKey) {
    return _progress.wordNotes[wordKey];
  }

  Future<void> saveNote(String wordKey, String note) async {
    Map<String, String> newNotes = Map.from(_progress.wordNotes);
    if (note.isEmpty) {
      newNotes.remove(wordKey);
    } else {
      newNotes[wordKey] = note;
    }

    _progress = _progress.copyWith(wordNotes: newNotes);
    await saveProgress();
    notifyListeners();
  }

  void _checkAndUpdateStreak() {
    final now = DateTime.now();
    final lastDate = _progress.lastStudyDate;

    final difference = now.difference(lastDate).inDays;
    int previousStreak = _progress.streakDays;

    if (difference == 1) {
      // Lanjut streak
      _progress = _progress.copyWith(
        streakDays: _progress.streakDays + 1,
      );
    } else if (difference > 1) {
      // Streak putus
      _progress = _progress.copyWith(streakDays: 1);
    }
    // difference == 0 berarti masih hari yang sama, tidak update streak
    
    // Show streak notification if streak increased
    if (_progress.streakDays > previousStreak && _notificationsEnabled) {
      NotificationService().showStreakNotification(
        streakDays: _progress.streakDays,
      );
    }
  }

  int getCategoryProgress(String category) {
    return _progress.categoryProgress[category] ?? 0;
  }

  Future<void> resetProgress() async {
    _progress = UserProgress();
    _previousLevel = 1;
    _previousWordsLearned = 0;
    await saveProgress();
    notifyListeners();
  }

  Future<void> toggleNotifications() async {
    _notificationsEnabled = !_notificationsEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', _notificationsEnabled);

    if (_notificationsEnabled) {
      await NotificationService().requestPermission();
      await _scheduleReminder();
    } else {
      await NotificationService().cancelNotification('daily_reminder'.hashCode);
    }

    notifyListeners();
  }

  Future<void> setReminderTime(int hour, int minute) async {
    _reminderHour = hour;
    _reminderMinute = minute;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminder_hour', hour);
    await prefs.setInt('reminder_minute', minute);

    if (_notificationsEnabled) {
      await _scheduleReminder();
    }

    notifyListeners();
  }

  Future<void> _scheduleReminder() async {
    await NotificationService().scheduleDailyReminder(
      hour: _reminderHour,
      minute: _reminderMinute,
      title: '📚 Waktunya Belajar!',
      body: 'Yuk tingkatkan kosakata Arabmu hari ini! Jangan lupa belajar di Mufrodatku.',
    );
  }

  Future<void> showStudyReminder() async {
    await NotificationService().showStudyReminderNotification(
      title: '📖 Ayo Belajar!',
      body: 'Kamu sudah belajar ${_progress.wordsLearned} kata hari ini. Tingkatkan lagi!',
    );
  }

  /// Show daily summary notification
  Future<void> showDailySummary() async {
    if (!_notificationsEnabled) return;
    
    await NotificationService().showDailySummaryNotification(
      wordsLearned: _progress.wordsLearned,
      quizzesCompleted: _progress.quizzesCompleted,
      totalXp: _progress.totalXp,
      streakDays: _progress.streakDays,
    );
  }
}
