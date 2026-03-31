import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../providers/kamus_provider.dart';
import '../../providers/progress_provider.dart';
import '../../models/word.dart';

class QuizMatchPage extends StatefulWidget {
  const QuizMatchPage({super.key});

  @override
  State<QuizMatchPage> createState() => _QuizMatchPageState();
}

class _QuizMatchPageState extends State<QuizMatchPage> with TickerProviderStateMixin {
  late AnimationController _timerController;
  late Animation<double> _timerAnimation;

  int _timeRemaining = 60;
  int _score = 0;
  int _combo = 0;
  int _questionNumber = 1;
  static const int _maxQuestions = 5;

  List<Word> _words = [];
  List<String> _translations = [];

  // Matching state
  int? _selectedWordIndex;
  Map<int, int> _connections = {}; // wordIndex -> translationIndex
  Set<int> _correctMatches = {};
  Set<int> _wrongMatches = {};

  Timer? _timer;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      duration: const Duration(seconds: 60),
      vsync: this,
    );
    _timerAnimation = CurvedAnimation(
      parent: _timerController,
      curve: Curves.linear,
    );
    _generateQuestion();
    _startTimer();
    _timerController.forward();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0 && !_isGameOver) {
        setState(() {
          _timeRemaining--;
        });
        _timerController.animateTo(
          (_timeRemaining - 1) / 60,
          duration: const Duration(seconds: 1),
          curve: Curves.linear,
        );
      } else {
        _endGame();
      }
    });
  }

  void _generateQuestion() {
    final kamusProvider = context.read<KamusProvider>();
    final allWords = kamusProvider.words.toList()..shuffle();

    setState(() {
      _words = allWords.take(5).toList();
      _translations = _words.map((w) => w.indo).toList()..shuffle();
      _connections = {};
      _correctMatches = {};
      _wrongMatches = {};
      _selectedWordIndex = null;
    });
  }

  void _selectWord(int index) {
    if (_correctMatches.contains(index) || _isGameOver) return;
    
    setState(() {
      _selectedWordIndex = index;
    });
  }

  void _selectTranslation(int index) {
    if (_selectedWordIndex == null || _isGameOver) return;

    final wordIndex = _selectedWordIndex!;
    final isCorrect = _words[wordIndex].indo == _translations[index];

    setState(() {
      _connections[wordIndex] = index;
      if (isCorrect) {
        _correctMatches.add(wordIndex);
        _score += 10 + (_combo * 2);
        _combo++;
        
        // Check if all matches are correct
        if (_correctMatches.length == _words.length) {
          if (_questionNumber < _maxQuestions) {
            // Next question after delay
            Future.delayed(const Duration(milliseconds: 800), () {
              if (mounted) {
                setState(() {
                  _questionNumber++;
                  _generateQuestion();
                });
              }
            });
          } else {
            _endGame();
          }
        }
      } else {
        _wrongMatches.add(wordIndex);
        _combo = 0;
        // Clear wrong match after delay
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _connections.remove(wordIndex);
              _wrongMatches.remove(wordIndex);
            });
          }
        });
      }
      _selectedWordIndex = null;
    });
  }

  void _endGame() {
    _timer?.cancel();
    _timerController.stop();
    setState(() {
      _isGameOver = true;
    });

    // Save score to progress
    final progressProvider = context.read<ProgressProvider>();
    progressProvider.addXp(_score);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _score >= 200 ? Colors.amber.shade100 : Colors.blue.shade100,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _score >= 200 ? '🏆' : '🎯',
                  style: const TextStyle(fontSize: 48),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Quiz Selesai!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildScoreRow('Skor Akhir', '$_score', Colors.green),
            _buildScoreRow('Pertanyaan', '$_questionNumber / $_maxQuestions', Colors.blue),
            _buildScoreRow('Waktu Tersisa', '$_timeRemaining detik', Colors.orange),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _score >= 200 ? Colors.amber.shade50 : Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _score >= 200 ? Colors.amber : Colors.green),
              ),
              child: Text(
                _score >= 200 
                  ? '🌟 Luar biasa! Kamu hebat sekali!' 
                  : _score >= 100 
                    ? '👍 Bagus! Terus berlatih!' 
                    : '💪 Jangan menyerah, coba lagi!',
                style: const TextStyle(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Kembali', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.pop(context);
                // Restart quiz
                Navigator.pop(context);
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizMatchPage()),
                    );
                  }
                });
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.green.shade700,
                side: BorderSide(color: Colors.green.shade700),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Main Lagi', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade700,
              Colors.blue.shade600,
              Colors.blue.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with stats
              _buildHeader(),
              
              // Timer bar
              _buildTimerBar(),
              
              // Question indicator
              _buildQuestionIndicator(),
              
              const SizedBox(height: 16),
              
              // Matching area
              Expanded(
                child: _buildMatchingArea(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () {
              _timer?.cancel();
              Navigator.pop(context);
            },
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Score
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Skor',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  '$_score',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // Combo
          if (_combo > 1)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 4),
                  Text(
                    'x$_combo',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimerBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _timerAnimation,
            builder: (context, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 8,
                  color: Colors.white.withValues(alpha: 0.3),
                  child: FractionallySizedBox(
                    widthFactor: _timerAnimation.value,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _timeRemaining > 20
                              ? [Colors.green.shade400, Colors.green.shade600]
                              : _timeRemaining > 10
                                  ? [Colors.orange.shade400, Colors.orange.shade600]
                                  : [Colors.red.shade400, Colors.red.shade600],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '⏱️ Waktu',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
              ),
              Text(
                '$_timeRemaining s',
                style: TextStyle(
                  color: _timeRemaining > 20
                      ? Colors.white
                      : _timeRemaining > 10
                          ? Colors.amber
                          : Colors.red.shade300,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_maxQuestions, (index) {
          final isCompleted = index < _questionNumber;
          final isCurrent = index == _questionNumber - 1;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isCurrent ? 32 : 12,
            height: 12,
            decoration: BoxDecoration(
              color: isCompleted
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(6),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMatchingArea() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Words column (Arabic)
          Expanded(
            child: Column(
              children: List.generate(_words.length, (index) {
                final isCorrect = _correctMatches.contains(index);
                final isWrong = _wrongMatches.contains(index);
                final isSelected = _selectedWordIndex == index;
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildWordCard(
                    word: _words[index].arab,
                    index: index,
                    isCorrect: isCorrect,
                    isWrong: isWrong,
                    isSelected: isSelected,
                    isArabic: true,
                  ),
                );
              }),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Translations column (Indonesian)
          Expanded(
            child: Column(
              children: List.generate(_translations.length, (index) {
                final isMatched = _connections.containsValue(index);
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildTranslationCard(
                    translation: _translations[index],
                    index: index,
                    isMatched: isMatched,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordCard({
    required String word,
    required int index,
    required bool isCorrect,
    required bool isWrong,
    required bool isSelected,
    required bool isArabic,
  }) {
    Color bgColor;
    Color borderColor;
    
    if (isCorrect) {
      bgColor = Colors.green.shade50;
      borderColor = Colors.green;
    } else if (isWrong) {
      bgColor = Colors.red.shade50;
      borderColor = Colors.red;
    } else if (isSelected) {
      bgColor = Colors.blue.shade50;
      borderColor = Colors.blue;
    } else {
      bgColor = Colors.grey.shade50;
      borderColor = Colors.grey.shade300;
    }

    return GestureDetector(
      onTap: () => isArabic ? _selectWord(index) : _selectTranslation(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: borderColor.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            word,
            style: TextStyle(
              fontSize: isArabic ? 20 : 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildTranslationCard({
    required String translation,
    required int index,
    required bool isMatched,
  }) {
    return GestureDetector(
      onTap: () => _selectTranslation(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isMatched ? Colors.green.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isMatched ? Colors.green : Colors.grey.shade300,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            translation,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isMatched ? Colors.green.shade700 : Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
