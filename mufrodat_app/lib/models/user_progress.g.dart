// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProgress _$UserProgressFromJson(Map<String, dynamic> json) => UserProgress(
  totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
  currentXp: (json['currentXp'] as num?)?.toInt() ?? 0,
  level: (json['level'] as num?)?.toInt() ?? 1,
  wordsLearned: (json['wordsLearned'] as num?)?.toInt() ?? 0,
  quizzesCompleted: (json['quizzesCompleted'] as num?)?.toInt() ?? 0,
  correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
  streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
  lastStudyDate: json['lastStudyDate'] == null
      ? null
      : DateTime.parse(json['lastStudyDate'] as String),
  categoryProgress: (json['categoryProgress'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, (e as num).toInt()),
  ),
  bookmarkedWords: (json['bookmarkedWords'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  wordNotes: (json['wordNotes'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, e as String),
  ),
);

Map<String, dynamic> _$UserProgressToJson(UserProgress instance) =>
    <String, dynamic>{
      'totalXp': instance.totalXp,
      'currentXp': instance.currentXp,
      'level': instance.level,
      'wordsLearned': instance.wordsLearned,
      'quizzesCompleted': instance.quizzesCompleted,
      'correctAnswers': instance.correctAnswers,
      'streakDays': instance.streakDays,
      'lastStudyDate': instance.lastStudyDate.toIso8601String(),
      'categoryProgress': instance.categoryProgress,
      'bookmarkedWords': instance.bookmarkedWords,
      'wordNotes': instance.wordNotes,
    };
