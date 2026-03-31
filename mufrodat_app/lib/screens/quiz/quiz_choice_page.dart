import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:math';
import '../../providers/kamus_provider.dart';
import '../../providers/progress_provider.dart';
import '../../models/word.dart';

class QuizChoicePage extends StatefulWidget {
  const QuizChoicePage({super.key});

  @override
  State<QuizChoicePage> createState() => _QuizChoicePageState();
}

class _QuizChoicePageState extends State<QuizChoicePage> {
  late Animation<double> _timerAnimation;

  int _timeRemaining = 10;
  int _score = 0;
  int _combo = 0;
  int _questionNumber = 1;
  static const int _maxQuestions = 10;

  List<Word> _allWords = [];
  late Word _currentWord;
  late List<String> _options;
  int? _selectedIndex;
  bool _isAnswered = false;

  Timer? _timer;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _timerAnimation = AlwaysStoppedAnimation(1.0);
    _loadWords();
    _startTimer();
  }

  void _loadWords() {
    final kamusProvider = context.read<KamusProvider>();
    _allWords = kamusProvider.words.toList()..shuffle();
    _generateQuestion();
  }

  void _generateQuestion() {
    if (_allWords.isEmpty) {
      _endGame();
      return;
    }

    final random = Random();
    _currentWord = _allWords.removeAt(random.nextInt(_allWords.length));

    // Generate options (1 correct + 3 wrong)
    final wrongOptions = <String>[];
    while (wrongOptions.length < 3) {
      final randomWord = _allWords[random.nextInt(_allWords.length)];
      if (!wrongOptions.contains(randomWord.indo) && randomWord.indo != _currentWord.indo) {
        wrongOptions.add(randomWord.indo);
      }
    }

    _options = [...wrongOptions, _currentWord.indo]..shuffle();

    setState(() {
      _selectedIndex = null;
      _isAnswered = false;
      _timeRemaining = 10;
      _timerAnimation = AlwaysStoppedAnimation(1.0);
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0 && !_isGameOver) {
        setState(() {
          _timeRemaining--;
          _timerAnimation = AlwaysStoppedAnimation(_timeRemaining / 10);
        });
      } else if (!_isAnswered && !_isGameOver) {
        // Time's up
        setState(() {
          _isAnswered = true;
          _combo = 0;
        });
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted && !_isGameOver) {
            if (_questionNumber >= _maxQuestions) {
              _endGame();
            } else {
              setState(() {
                _questionNumber++;
                _generateQuestion();
              });
            }
          }
        });
      }
    });
  }

  void _selectAnswer(int index) {
    if (_isAnswered || _isGameOver) return;

    final isCorrect = _options[index] == _currentWord.indo;

    setState(() {
      _selectedIndex = index;
      _isAnswered = true;
    });

    if (isCorrect) {
      final timeBonus = _timeRemaining * 2;
      final comboBonus = _combo * 5;
      final totalXp = 10 + timeBonus + comboBonus;
      
      setState(() {
        _score += totalXp;
        _combo++;
      });

      // Add XP to progress
      context.read<ProgressProvider>().addXp(totalXp);
    } else {
      setState(() {
        _combo = 0;
      });
    }

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted && !_isGameOver) {
        if (_questionNumber >= _maxQuestions) {
          _endGame();
        } else {
          setState(() {
            _questionNumber++;
            _generateQuestion();
          });
        }
      }
    });
  }

  void _endGame() {
    _timer?.cancel();
    setState(() {
      _isGameOver = true;
    });

    // accuracy is calculated but not used - can be used for future features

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
            _buildScoreRow('Combo Tertinggi', '🔥 x$_combo', Colors.orange),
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
                Navigator.pop(context);
                Navigator.pop(context);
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
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizChoicePage()),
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
              Colors.green.shade700,
              Colors.green.shade600,
              Colors.blue.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildTimerBar(),
              _buildQuestionIndicator(),
              const SizedBox(height: 16),
              Expanded(child: _buildQuestionArea()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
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
                          colors: _timeRemaining > 5
                              ? [Colors.green.shade400, Colors.green.shade600]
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
                  color: _timeRemaining > 5
                      ? Colors.white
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
          final isCompleted = index < _questionNumber - 1;
          final isCurrent = index == _questionNumber - 1;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: isCurrent ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: isCompleted
                  ? Colors.white
                  : isCurrent
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildQuestionArea() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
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
      child: Column(
        children: [
          // Question
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blue.shade50,
                  Colors.blue.shade100,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.blue.shade200, width: 2),
            ),
            child: Column(
              children: [
                Text(
                  'Apa arti dari kata ini?',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _currentWord.arab,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF059669),
                  ),
                  textDirection: TextDirection.rtl,
                ),
                if (_currentWord.image != null && _currentWord.image!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    _currentWord.image!,
                    style: const TextStyle(fontSize: 64),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Options
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
              itemCount: 4,
              itemBuilder: (context, index) {
                return _buildOptionButton(index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(int index) {
    final isSelected = _selectedIndex == index;
    final isCorrect = _options[index] == _currentWord.indo;
    
    Color bgColor;
    Color borderColor;
    Color textColor;

    if (_isAnswered) {
      if (isCorrect) {
        bgColor = Colors.green.shade50;
        borderColor = Colors.green;
        textColor = Colors.green.shade700;
      } else if (isSelected) {
        bgColor = Colors.red.shade50;
        borderColor = Colors.red;
        textColor = Colors.red.shade700;
      } else {
        bgColor = Colors.grey.shade50;
        borderColor = Colors.grey.shade300;
        textColor = Colors.grey.shade400;
      }
    } else {
      bgColor = Colors.white;
      borderColor = isSelected ? Colors.blue : Colors.grey.shade300;
      textColor = Colors.grey.shade800;
    }

    return InkWell(
      onTap: () => _selectAnswer(index),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Center(
          child: Text(
            _options[index],
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
