import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dashboard_content.dart';
import 'kamus_content.dart';
import 'muhadasah_content.dart';
import 'about_content.dart';
import 'settings_content.dart';
import '../../widgets/exit_confirm_dialog.dart';

class DashboardHome extends StatefulWidget {
  const DashboardHome({super.key});

  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {
  int _selectedIndex = 0;
  bool _isSidebarOpen = false; // Default closed untuk mobile

  final List<Widget> _pages = [
    const DashboardContent(),
    const KamusContent(),
    const MuhadasahContent(),
    const AboutContent(),
    const SettingsContent(),
  ];

  void _handleBackButton() {
    showExitConfirmDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackButton();
      },
      child: Scaffold(
        body: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
      ),
    );
  }

  /// Layout untuk Mobile (Android/iOS)
  Widget _buildMobileLayout() {
    return Column(
      children: [
        // Top Bar untuk Mobile
        _buildMobileTopBar(),

        // Content
        Expanded(
          child: _pages[_selectedIndex],
        ),

        // Bottom Navigation Bar untuk Mobile
        _buildMobileBottomBar(),
      ],
    );
  }

  /// Layout untuk Desktop/Web
  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Sidebar
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: _isSidebarOpen ? 280 : 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF059669),
                Color(0xFF047857),
                Color(0xFF065F46),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(4, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              // Logo Section - Fixed height
              SizedBox(
                height: 80,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/team/logo',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                '🕌',
                                style: TextStyle(fontSize: 32),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    if (_isSidebarOpen) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mufrodatku',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Islamic App',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const Divider(color: Colors.white24, height: 1),

              // Navigation Items - Flexible with ListView
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    _buildNavItem(
                      index: 0,
                      icon: Icons.dashboard_outlined,
                      activeIcon: Icons.dashboard,
                      label: 'Dashboard',
                      emoji: '🏠',
                    ),
                    _buildNavItem(
                      index: 1,
                      icon: Icons.book_outlined,
                      activeIcon: Icons.book,
                      label: 'Kamus',
                      emoji: '📖',
                    ),
                    _buildNavItem(
                      index: 2,
                      icon: Icons.record_voice_over_outlined,
                      activeIcon: Icons.record_voice_over,
                      label: 'Muhadasah',
                      emoji: '🗣️',
                    ),
                    _buildNavItem(
                      index: 3,
                      icon: Icons.info_outline,
                      activeIcon: Icons.info,
                      label: 'Tentang',
                      emoji: 'ℹ️',
                    ),
                    _buildNavItem(
                      index: 4,
                      icon: Icons.settings_outlined,
                      activeIcon: Icons.settings,
                      label: 'Pengaturan',
                      emoji: '⚙️',
                    ),
                    const Divider(color: Colors.white24, height: 1),
                    _buildBookmarkItem(),
                  ],
                ),
              ),

              // Footer - App Info (Fixed height)
              SizedBox(
                height: 50,
                child: Center(
                  child: Text(
                    'Mufrodatku v1.0.0',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Main Content
        Expanded(
          child: Column(
            children: [
              // Top Bar - Fixed height
              SizedBox(
                height: 70,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isSidebarOpen = !_isSidebarOpen;
                          });
                        },
                        icon: Icon(
                          _isSidebarOpen
                              ? Icons.menu_open
                              : Icons.menu,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _getAppBarTitle(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF059669),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _selectedIndex = 4;
                          });
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.settings,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Page Content - Flexible and scrollable
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _pages[_selectedIndex],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Top Bar untuk Mobile
  Widget _buildMobileTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF059669),
            Color(0xFF10B981),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/team/logo',
                        width: 32,
                        height: 32,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Text(
                            '🕌',
                            style: TextStyle(fontSize: 24),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Mufrodatku',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _getAppBarTitle(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _selectedIndex = 4;
              });
            },
            icon: const Icon(
              Icons.settings,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom Navigation Bar untuk Mobile
  Widget _buildMobileBottomBar() {
    return Container(
      padding: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildMobileNavItem(0, '🏠', 'Home'),
          _buildMobileNavItem(1, '📖', 'Kamus'),
          _buildMobileNavItem(2, '🗣️', 'Muhadasah'),
          _buildMobileNavItem(3, 'ℹ️', 'Tentang'),
          _buildMobileNavItem(4, '⚙️', 'Settings'),
        ],
      ),
    );
  }

  Widget _buildMobileNavItem(int index, String emoji, String label) {
    final isSelected = _selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.green.shade50 : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                emoji,
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? Colors.green.shade700 : Colors.grey.shade600,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookmarkItem() {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, '/bookmark');
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              Icons.bookmark,
              color: Colors.white.withValues(alpha: 0.9),
              size: 24,
            ),
            if (_isSidebarOpen) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Bookmark',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required String emoji,
  }) {
    final isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white.withValues(alpha: 0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? Colors.white : Colors.white70,
                size: 24,
              ),
              if (_isSidebarOpen) ...[
                const SizedBox(width: 12),
                Text(
                  emoji,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _getAppBarTitle() {
    const titles = [
      'Dashboard',
      'Kamus Mufrodat',
      'Muhadasah',
      'Tentang Aplikasi',
      'Pengaturan',
    ];
    return titles[_selectedIndex];
  }
}
