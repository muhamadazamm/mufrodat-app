import 'package:flutter/material.dart';
import '../../widgets/exit_confirm_dialog.dart';
import 'quiz_match_page.dart';
import 'quiz_choice_page.dart';
import 'quiz_spelling_page.dart';

class QuizHomePage extends StatelessWidget {
  const QuizHomePage({super.key});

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
            // App Bar
            SliverAppBar(
              expandedHeight: 180,
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text(
                  'Quiz Center',
                  style: TextStyle(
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
                        Colors.purple.shade700,
                        Colors.purple.shade600,
                        Colors.blue.shade700,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Card
                    _buildHeaderCard(),
                    
                    const SizedBox(height: 20),
                    
                    // Section Title
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.purple.shade700,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Pilih Mode Quiz',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Quiz Modes Grid
                    _buildQuizModesGrid(context),
                    
                    const SizedBox(height: 20),
                    
                    // Tips Card
                    _buildTipsCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple.shade50,
            Colors.blue.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.purple.shade200, width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Text('🎯', style: TextStyle(fontSize: 40)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quiz Center',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Uji kemampuanmu dengan berbagai mode quiz!',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizModesGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.9,
      children: [
        _buildQuizModeCard(
          context,
          '🧩',
          'Jodohkan Kata',
          'Cocokkan kata Arab dengan artinya',
          Colors.blue,
          'Menarik garis untuk mencocokkan kata dengan terjemahannya. Latih kemampuan memorimu!',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QuizMatchPage()),
            );
          },
        ),
        _buildQuizModeCard(
          context,
          '✅',
          'Pilihan Ganda',
          'Pilih jawaban yang benar',
          Colors.green,
          'Pilih terjemahan yang tepat dari 4 pilihan jawaban. Hati-hati dengan waktu!',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QuizChoicePage()),
            );
          },
        ),
        _buildQuizModeCard(
          context,
          '✏️',
          'Ejaan Kata',
          'Susun huruf menjadi kata',
          Colors.orange,
          'Susun huruf-huruf Arab menjadi kata yang benar. Latih kemampuan menulis!',
          () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QuizSpellingPage()),
            );
          },
        ),
        _buildQuizModeCard(
          context,
          '🔥',
          'Quiz Cepat',
          'Segera hadir',
          Colors.red,
          'Jawab sebanyak mungkin soal dalam waktu terbatas. Mode untuk para ahli!',
          null,
        ),
      ],
    );
  }

  Widget _buildQuizModeCard(
    BuildContext context,
    String emoji,
    String title,
    String subtitle,
    Color color,
    String description,
    VoidCallback? onTap,
  ) {
    final isComingSoon = onTap == null;
    
    return InkWell(
      onTap: isComingSoon ? null : onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isComingSoon ? Colors.grey.shade300 : color.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isComingSoon ? Colors.grey : color).withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isComingSoon 
                    ? Colors.grey.shade100 
                    : color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 40),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isComingSoon ? Colors.grey.shade400 : color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isComingSoon 
                    ? Colors.grey.shade400 
                    : Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            if (isComingSoon) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Segera Hadir',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.shade200, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('💡', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              const Text(
                'Tips Quiz',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTipItem('🎯', 'Fokus dan teliti dalam menjawab'),
          const SizedBox(height: 8),
          _buildTipItem('⏱️', 'Perhatikan waktu yang tersisa'),
          const SizedBox(height: 8),
          _buildTipItem('🔥', 'Jawab berturut-turut benar untuk combo'),
          const SizedBox(height: 8),
          _buildTipItem('⭐', 'Dapatkan XP untuk meningkatkan level'),
        ],
      ),
    );
  }

  Widget _buildTipItem(String emoji, String text) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade700,
            ),
          ),
        ),
      ],
    );
  }
}
