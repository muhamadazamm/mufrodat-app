import 'package:flutter/material.dart';
import '../../widgets/exit_confirm_dialog.dart';

/// Placeholder page untuk fitur yang akan datang
class ComingSoonPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final String icon;
  final String description;

  const ComingSoonPage({
    super.key,
    this.title = 'Fitur Segera Hadir',
    this.subtitle = 'Coming Soon',
    this.icon = '🚧',
    this.description = 'Fitur ini sedang dalam pengembangan. Silakan cek kembali nanti!',
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        showExitConfirmDialog(context);
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 150,
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.teal.shade700,
                        Colors.teal.shade600,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      // Icon
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          icon,
                          style: const TextStyle(fontSize: 80),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Title
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF059669),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      // Subtitle
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade500,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Description
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.amber.shade200),
                        ),
                        child: Row(
                          children: [
                            const Text('💡', style: TextStyle(fontSize: 32)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                description,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      // Loading indicator
                      Column(
                        children: [
                          const CircularProgressIndicator(
                            color: Color(0xFF059669),
                            strokeWidth: 3,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Sedang dikembangkan...',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      // Back button
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Kembali'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Halaman Qibla Finder (placeholder)
class QiblaFinderPage extends StatelessWidget {
  const QiblaFinderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPage(
      title: 'Kiblat Finder',
      subtitle: 'Arah kiblat akurat',
      icon: '🧭',
      description: 'Temukan arah kiblat dengan akurat menggunakan kompas digital. Fitur ini akan segera hadir!',
    );
  }
}

/// Halaman Kalender Hijriah (placeholder)
class IslamicCalendarPage extends StatelessWidget {
  const IslamicCalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPage(
      title: 'Kalender Hijriah',
      subtitle: 'Tanggal Islam',
      icon: '📅',
      description: 'Lihat kalender Hijriah lengkap dengan tanggal penting Islam. Fitur ini akan segera hadir!',
    );
  }
}

/// Halaman Doa & Dzikir (placeholder)
class PrayerDhikrPage extends StatelessWidget {
  const PrayerDhikrPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPage(
      title: 'Doa & Dzikir',
      subtitle: 'Kumpulan doa pilihan',
      icon: '🤲',
      description: 'Kumpulan doa-doa pilihan dan dzikir harian untuk memperkuat keimanan. Fitur ini akan segera hadir!',
    );
  }
}
