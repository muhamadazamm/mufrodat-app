import 'package:json_annotation/json_annotation.dart';

part 'user_progress.g.dart';

@JsonSerializable()
class UserProgress {
  final int totalXp;
  final int currentXp;
  final int level;
  final int wordsLearned;
  final int quizzesCompleted;
  final int correctAnswers;
  final int streakDays;
  final DateTime lastStudyDate;
  final Map<String, int> categoryProgress;
  final List<String> bookmarkedWords;
  final Map<String, String> wordNotes;

  UserProgress({
    this.totalXp = 0,
    this.currentXp = 0,
    this.level = 1,
    this.wordsLearned = 0,
    this.quizzesCompleted = 0,
    this.correctAnswers = 0,
    this.streakDays = 0,
    DateTime? lastStudyDate,
    Map<String, int>? categoryProgress,
    List<String>? bookmarkedWords,
    Map<String, String>? wordNotes,
  })  : lastStudyDate = lastStudyDate ?? DateTime.now(),
        categoryProgress = categoryProgress ?? {},
        bookmarkedWords = bookmarkedWords ?? [],
        wordNotes = wordNotes ?? {};

  int get xpForNextLevel => level * 100;
  double get progressPercentage => currentXp / xpForNextLevel;
  
  String get levelTitle {
    if (level < 5) return 'Pemula';
    if (level < 10) return 'Menengah';
    if (level < 20) return 'Mahir';
    if (level < 30) return 'Expert';
    return 'Master';
  }

  String get levelBadge {
    if (level < 5) return '🌱';
    if (level < 10) return '🌿';
    if (level < 20) return '🌳';
    if (level < 30) return '⭐';
    return '👑';
  }

  int get accuracy {
    if (correctAnswers == 0) return 0;
    return ((correctAnswers / quizzesCompleted) * 100).toInt();
  }

  UserProgress copyWith({
    int? totalXp,
    int? currentXp,
    int? level,
    int? wordsLearned,
    int? quizzesCompleted,
    int? correctAnswers,
    int? streakDays,
    DateTime? lastStudyDate,
    Map<String, int>? categoryProgress,
    List<String>? bookmarkedWords,
    Map<String, String>? wordNotes,
  }) {
    return UserProgress(
      totalXp: totalXp ?? this.totalXp,
      currentXp: currentXp ?? this.currentXp,
      level: level ?? this.level,
      wordsLearned: wordsLearned ?? this.wordsLearned,
      quizzesCompleted: quizzesCompleted ?? this.quizzesCompleted,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      streakDays: streakDays ?? this.streakDays,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      categoryProgress: categoryProgress ?? this.categoryProgress,
      bookmarkedWords: bookmarkedWords ?? this.bookmarkedWords,
      wordNotes: wordNotes ?? this.wordNotes,
    );
  }

  factory UserProgress.fromJson(Map<String, dynamic> json) =>
      _$UserProgressFromJson(json);

  Map<String, dynamic> toJson() => _$UserProgressToJson(this);
}
