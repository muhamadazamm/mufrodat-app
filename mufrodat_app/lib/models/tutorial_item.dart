import 'package:flutter/material.dart';

class TutorialItem {
  final String title;
  final String description;
  final String emoji;
  final Color color;
  final String feature;

  TutorialItem({
    required this.title,
    required this.description,
    required this.emoji,
    required this.color,
    required this.feature,
  });
}

class TutorialData {
  static final List<TutorialItem> items = [
    TutorialItem(
      title: 'Selamat Datang di Mufrodatku',
      description: 'Belajar kosakata Arab dengan mudah dan menyenangkan. Mari mulai perjalanan belajarmu!',
      emoji: '🕌',
      color: const Color(0xFF059669),
      feature: 'welcome',
    ),
    TutorialItem(
      title: 'Kamus Mufrodat',
      description: '300+ kosakata Arab-Indonesia-Inggris dengan kategori lengkap. Cari, dengarkan, dan pelajari!',
      emoji: '📖',
      color: Colors.blue,
      feature: 'kamus',
    ),
    TutorialItem(
      title: 'Muhadasah',
      description: 'Praktik percakapan Arab sehari-hari dengan 36+ topik berbeda untuk berbagai situasi.',
      emoji: '🗣️',
      color: Colors.amber,
      feature: 'muhadasah',
    ),
    TutorialItem(
      title: 'Sistem Gamifikasi',
      description: 'Dapatkan XP, naik level, dan jaga streak belajarmu. Capai milestone dan jadi mahir!',
      emoji: '🏆',
      color: Colors.orange,
      feature: 'gamification',
    ),
    TutorialItem(
      title: 'Notifikasi & Pengingat',
      description: 'Aktifkan pengingat harian agar tidak lupa belajar. Terima notifikasi untuk setiap aktivitas!',
      emoji: '🔔',
      color: Colors.purple,
      feature: 'notifications',
    ),
  ];
}
