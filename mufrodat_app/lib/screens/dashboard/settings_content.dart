import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../providers/theme_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/voice_provider.dart';
import '../../widgets/exit_confirm_dialog.dart';
import '../onboarding_screen.dart';

class SettingsContent extends StatefulWidget {
  const SettingsContent({super.key});

  @override
  State<SettingsContent> createState() => _SettingsContentState();
}

class _SettingsContentState extends State<SettingsContent> {
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    // Get the available voices
    final voices = await _flutterTts.getVoices;
    // Log the available voices to the console
    debugPrint('Available TTS voices: ${voices.length} voices');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        showExitConfirmDialog(context);
      },
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(),

                const SizedBox(height: 32),

                // Section: Notifikasi
                _buildSectionTitle('🔔 Notifikasi Aktivitas'),
                const SizedBox(height: 16),
                _buildNotificationSettingsCard(context),

                const SizedBox(height: 24),

                // Section: Pengingat Harian
                _buildSectionTitle('⏰ Pengingat Harian'),
                const SizedBox(height: 16),
                _buildDailyReminderCard(context),

                const SizedBox(height: 24),

                // Section: Tema
                _buildSectionTitle('🎨 Tampilan'),
                const SizedBox(height: 16),
                _buildThemeCard(context, themeProvider),

                const SizedBox(height: 24),

                // Section: Suara
                _buildSectionTitle('🎙️ Suara'),
                const SizedBox(height: 16),
                _buildVoiceCard(context),

                const SizedBox(height: 24),

                // Section: Data & Progress
                _buildSectionTitle('📊 Data & Progress'),
                const SizedBox(height: 16),
                _buildDataCard(context),

                const SizedBox(height: 32),

                // App Version
                Center(
                  child: Text(
                    'Mufrodatku v1.0.0',
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVoiceCard(BuildContext context) {
    return Consumer<VoiceProvider>(
      builder: (context, voiceProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: _buildSettingItem(
            icon: Icons.record_voice_over,
            iconColor: Colors.purple,
            title: 'Bahasa Suara',
            subtitle: voiceProvider.selectedVoice == 'ar-SA' ? 'Arabic' : 'English',
            trailing: FutureBuilder<dynamic>(
              future: _flutterTts.getVoices,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  final voices = snapshot.data as List<dynamic>;
                  return DropdownButton<String>(
                    value: voiceProvider.selectedVoice,
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        voiceProvider.setVoice(newValue);
                      }
                    },
                    items: voices.map<DropdownMenuItem<String>>((dynamic voice) {
                      return DropdownMenuItem<String>(
                        value: voice['name'],
                        child: Text(voice['name']),
                      );
                    }).toList(),
                  );
                } else {
                  return const CircularProgressIndicator();
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF059669),
            Color(0xFF10B981),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white24,
            child: Text(
              '⚙️',
              style: TextStyle(fontSize: 32),
            ),
          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pengaturan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Kelola preferensi aplikasimu',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.green.shade700,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF059669),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationSettingsCard(BuildContext context) {
    return Consumer<ProgressProvider>(
      builder: (context, progressProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              _buildSettingItem(
                icon: Icons.notifications_active,
                iconColor: Colors.green,
                title: 'Notifikasi Aktivitas',
                subtitle: 'Tampilkan notifikasi saat belajar',
                trailing: Switch(
                  value: progressProvider.notificationsEnabled,
                  onChanged: (value) {
                    progressProvider.toggleNotifications();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          value ? 'Notifikasi diaktifkan' : 'Notifikasi dimatikan',
                        ),
                        backgroundColor: value ? Colors.green : Colors.orange,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ),
              
              const Divider(height: 1),
              
              _buildInfoItem(
                icon: Icons.bookmark,
                iconColor: Colors.red,
                title: 'Notifikasi Bookmark',
                subtitle: 'Notif saat simpan/hapus bookmark',
              ),
              
              const Divider(height: 1),
              
              _buildInfoItem(
                icon: Icons.emoji_events,
                iconColor: Colors.amber,
                title: 'Notifikasi Prestasi',
                subtitle: 'Level up, milestone, streak',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDailyReminderCard(BuildContext context) {
    return Consumer<ProgressProvider>(
      builder: (context, progressProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              _buildSettingItem(
                icon: Icons.access_time,
                iconColor: Colors.blue,
                title: 'Waktu Pengingat',
                subtitle: '${progressProvider.reminderHour.toString().padLeft(2, '0')}:${progressProvider.reminderMinute.toString().padLeft(2, '0')} WIB',
                trailing: const Icon(Icons.edit, color: Colors.grey),
                onTap: () async {
                  final TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: progressProvider.reminderHour,
                      minute: progressProvider.reminderMinute,
                    ),
                  );
                  
                  if (picked != null && context.mounted) {
                    progressProvider.setReminderTime(picked.hour, picked.minute);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Pengingat diatur pada ${picked.format(context)}'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
              
              const Divider(height: 1),
              
              _buildSettingItem(
                icon: Icons.notification_add,
                iconColor: Colors.purple,
                title: 'Test Notifikasi',
                subtitle: 'Coba notifikasi pengingat',
                trailing: const Icon(Icons.play_arrow, color: Colors.green),
                onTap: () {
                  progressProvider.showStudyReminder();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Notifikasi test dikirim!'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemeCard(BuildContext context, ThemeProvider themeProvider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _buildModernThemeToggle(themeProvider),
          
          const Divider(height: 1),
          
          _buildInfoItem(
            icon: Icons.palette,
            iconColor: Colors.pink,
            title: 'Tema Warna',
            subtitle: 'Hijau Islami (Default)',
          ),
        ],
      ),
    );
  }

  /// Modern theme toggle dengan visual yang lebih baik
  Widget _buildModernThemeToggle(ThemeProvider themeProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Icon container
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: themeProvider.isDarkMode
                  ? const Color(0xFF1A1A2E).withValues(alpha: 0.1)
                  : Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: themeProvider.isDarkMode 
                  ? const Color(0xFF1A1A2E)
                  : Colors.blue.shade700,
              size: 24,
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mode Gelap',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  themeProvider.isDarkMode ? 'Aktif' : 'Nonaktif',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          
          // Modern Toggle Switch
          _buildModernToggleSwitch(themeProvider),
        ],
      ),
    );
  }

  /// Toggle switch modern dengan animasi smooth
  Widget _buildModernToggleSwitch(ThemeProvider themeProvider) {
    return GestureDetector(
      onTap: () => themeProvider.toggleTheme(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 60,
        height: 32,
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? const LinearGradient(
                  colors: [Color(0xFF1A1A2E), Color(0xFF2D2D44)],
                )
              : LinearGradient(
                  colors: [Colors.green.shade600, Colors.green.shade400],
                ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: themeProvider.isDarkMode
                  ? Colors.black.withValues(alpha: 0.3)
                  : Colors.green.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Icons
            Positioned(
              left: 8,
              top: 8,
              child: Icon(
                Icons.light_mode,
                size: 16,
                color: themeProvider.isDarkMode
                    ? Colors.white38
                    : Colors.white,
              ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Icon(
                Icons.dark_mode,
                size: 16,
                color: themeProvider.isDarkMode
                    ? Colors.white
                    : Colors.white38,
              ),
            ),
            // Toggle thumb
            AnimatedAlign(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment: themeProvider.isDarkMode
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.all(4),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _buildSettingItem(
            icon: Icons.school,
            iconColor: Colors.blue,
            title: 'Lihat Tutorial',
            subtitle: 'Pelajari fitur aplikasi',
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () {
              _showTutorialDialog(context);
            },
          ),
          
          const Divider(height: 1),
          
          _buildSettingItem(
            icon: Icons.bar_chart,
            iconColor: Colors.teal,
            title: 'Lihat Statistik',
            subtitle: 'Lihat progress belajarmu',
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ),
          
          const Divider(height: 1),
          
          _buildSettingItem(
            icon: Icons.download,
            iconColor: Colors.orange,
            title: 'Export Data',
            subtitle: 'Download data progress',
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            onTap: () {
              Navigator.pushNamed(context, '/export');
            },
          ),
          
          const Divider(height: 1),
          
          _buildSettingItem(
            icon: Icons.delete_outline,
            iconColor: Colors.red,
            title: 'Reset Progress',
            subtitle: 'Hapus semua data progress',
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.red),
            onTap: () {
              _showResetDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showTutorialDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.school, color: Color(0xFF059669)),
            SizedBox(width: 8),
            Text('Tutorial'),
          ],
        ),
        content: const Text(
          'Apakah kamu ingin melihat tutorial aplikasi dari awal?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const OnboardingScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Lihat'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.warning, color: Colors.red.shade700, size: 32),
        ),
        title: const Text(
          'Reset Progress?',
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'Semua data progressmu akan dihapus termasuk level, XP, dan statistik. Tindakan ini tidak dapat dibatalkan!',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Call the resetProgress method from ProgressProvider
              context.read<ProgressProvider>().resetProgress();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.white),
                      const SizedBox(width: 8),
                      const Text('Progress berhasil direset'),
                    ],
                  ),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
