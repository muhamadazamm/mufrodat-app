import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  // Channel IDs
  static const String _activityChannelId = 'mufrodatku_activity';
  static const String _reminderChannelId = 'mufrodatku_daily_reminder';
  static const String _achievementChannelId = 'mufrodatku_achievement';

  Future<void> init() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _isInitialized = true;
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle navigation based on payload
    switch (response.payload) {
      case 'word_learned':
        // Navigate to kamus page
        break;
      case 'quiz_completed':
        // Navigate to quiz page
        break;
      case 'level_up':
        // Navigate to dashboard
        break;
      case 'daily_reminder':
        // Navigate to dashboard
        break;
    }
  }

  Future<void> requestPermission() async {
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _notifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Notifikasi saat mempelajari kata baru
  Future<void> showWordLearnedNotification({
    required String wordArab,
    required String wordIndo,
    required int xpEarned,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _activityChannelId,
      'Aktivitas Belajar',
      channelDescription: 'Notifikasi aktivitas belajar kosakata',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF059669),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: false,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '✅ Kata Dipelajari',
      '$wordArab ($wordIndo)\n+$xpEarned XP',
      details,
      payload: 'word_learned',
    );
  }

  /// Notifikasi saat menyelesaikan kuis
  Future<void> showQuizCompletedNotification({
    required int score,
    required int totalQuestions,
    required int xpEarned,
    required bool isPerfectScore,
  }) async {
    final emoji = isPerfectScore ? '🏆' : '✅';
    final title = isPerfectScore ? 'Sempurna!' : 'Kuis Selesai';
    
    final androidDetails = AndroidNotificationDetails(
      _activityChannelId,
      'Aktivitas Belajar',
      channelDescription: 'Notifikasi aktivitas belajar kosakata',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
      color: isPerfectScore ? const Color(0xFFFFD700) : const Color(0xFF059669),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: false,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '$emoji $title',
      'Skor: $score/$totalQuestions\n+$xpEarned XP',
      details,
      payload: 'quiz_completed',
    );
  }

  /// Notifikasi saat naik level
  Future<void> showLevelUpNotification({
    required int newLevel,
    required String levelTitle,
    required String levelBadge,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _achievementChannelId,
      'Pencapaian',
      channelDescription: 'Notifikasi pencapaian dan level up',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFFFFD700),
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '🎉 Naik Level!',
      'Selamat! Kamu mencapai level $newLevel ($levelBadge $levelTitle)',
      details,
      payload: 'level_up',
    );
  }

  /// Notifikasi saat menambah bookmark
  Future<void> showBookmarkNotification({
    required String wordArab,
    required bool isAdding,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _activityChannelId,
      'Aktivitas Belajar',
      channelDescription: 'Notifikasi aktivitas belajar kosakata',
      importance: Importance.low,
      priority: Priority.low,
      icon: '@mipmap/ic_launcher',
      color: isAdding ? const Color(0xFF059669) : Colors.grey,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: false,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      isAdding ? '📑 Disimpan' : '📑 Dihapus',
      '$wordArab ${isAdding ? 'ditambahkan ke bookmark' : 'dihapus dari bookmark'}',
      details,
      payload: 'bookmark',
    );
  }

  /// Notifikasi saat menambah kata ke favorit
  Future<void> showFavoriteNotification({
    required String wordArab,
    required bool isAdding,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _activityChannelId,
      'Aktivitas Belajar',
      channelDescription: 'Notifikasi aktivitas belajar kosakata',
      importance: Importance.low,
      priority: Priority.low,
      icon: '@mipmap/ic_launcher',
      color: isAdding ? Colors.red : Colors.grey,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: false,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      isAdding ? '❤️ Disukai' : '💔 Dihapus',
      '$wordArab ${isAdding ? 'ditambahkan ke favorit' : 'dihapus dari favorit'}',
      details,
      payload: 'favorite',
    );
  }

  /// Notifikasi streak harian
  Future<void> showStreakNotification({
    required int streakDays,
  }) async {
    final emoji = streakDays >= 7 ? '🔥' : streakDays >= 3 ? '💪' : '✨';
    
    final androidDetails = AndroidNotificationDetails(
      _achievementChannelId,
      'Pencapaian',
      channelDescription: 'Notifikasi pencapaian dan level up',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: streakDays >= 7 ? Colors.orange : const Color(0xFF059669),
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '$emoji Streak Terjaga!',
      'Hebat! Kamu sudah belajar $streakDays hari berturut-turut',
      details,
      payload: 'streak',
    );
  }

  /// Notifikasi milestone (kata ke-10, ke-50, ke-100, dll)
  Future<void> showMilestoneNotification({
    required int wordsLearned,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _achievementChannelId,
      'Pencapaian',
      channelDescription: 'Notifikasi pencapaian dan level up',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF059669),
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '🎯 Milestone Tercapai!',
      'Kamu telah mempelajari $wordsLearned kata! Terus semangat! 🚀',
      details,
      payload: 'milestone',
    );
  }

  /// Notifikasi aktivitas belajar harian (summary)
  Future<void> showDailySummaryNotification({
    required int wordsLearned,
    required int quizzesCompleted,
    required int totalXp,
    required int streakDays,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _activityChannelId,
      'Aktivitas Belajar',
      channelDescription: 'Notifikasi aktivitas belajar kosakata',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF059669),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: false,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    final message = '''📖 Kata: $wordsLearned
📝 Kuis: $quizzesCompleted
⭐ XP: $totalXp
🔥 Streak: $streakDays hari''';

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '📊 Ringkasan Belajar Hari Ini',
      message,
      details,
      payload: 'daily_summary',
    );
  }

  /// Notifikasi pengingat belajar
  Future<void> showStudyReminderNotification({
    required String title,
    required String body,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _reminderChannelId,
      'Pengingat Belajar',
      channelDescription: 'Pengingat untuk belajar setiap hari',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF059669),
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: 'study_reminder',
    );
  }

  /// Schedule daily reminder
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _reminderChannelId,
      'Pengingat Harian',
      channelDescription: 'Pengingat belajar harian',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF059669),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      'daily_reminder'.hashCode,
      title,
      body,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Cancel notification by ID
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}
