import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:math';
import '../../providers/kamus_provider.dart';
import '../../providers/progress_provider.dart';
import '../../models/word.dart';

class QuizSpellingPage extends StatefulWidget {
  const QuizSpellingPage({super.key});

  @override
  State<QuizSpellingPage> createState() => _QuizSpellingPageState();
}

class _QuizSpellingPageState extends State<QuizSpellingPage> {
  int _score = 0;
  int _combo = 0;
  int _questionNumber = 1;
  static const int _maxQuestions = 10;

  List<Word> _allWords = [];
  late Word _currentWord;
  List<String> _scrambledLetters = [];
  List<String> _selectedLetters = [];
  bool _isAnswered = false;

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  void _loadWords() {
    final kamusProvider = context.read<KamusProvider>();
    // Filter words that have Arabic text
    _allWords = kamusProvider.words
        .where((w) => w.arab.isNotEmpty)
        .toList()
      ..shuffle();
    _generateQuestion();
  }

  void _generateQuestion() {
    if (_allWords.isEmpty || _questionNumber > _maxQuestions) {
      _endGame();
      return;
    }

    final random = Random();
    _currentWord = _allWords.removeAt(random.nextInt(_allWords.length));

    // Get Arabic letters and scramble them
    final letters = _currentWord.arab.split('');
    _scrambledLetters = List.from(letters)..shuffle();
    
    setState(() {
      _selectedLetters = [];
      _isAnswered = false;
    });
  }

  void _selectLetter(int index) {
    if (_isAnswered) return;

    final letter = _scrambledLetters[index];
    setState(() {
      _selectedLetters.add(letter);
      _scrambledLetters.removeAt(index);
    });

    // Check if word is complete
    if (_selectedLetters.length == _currentWord.arab.length) {
      _checkAnswer();
    }
  }

  void _deselectLetter(int index) {
    if (_isAnswered) return;

    final letter = _selectedLetters[index];
    setState(() {
      _scrambledLetters.add(letter);
      _selectedLetters.removeAt(index);
    });
  }

  void _checkAnswer() {
    final answer = _selectedLetters.join();
    final isCorrect = answer == _currentWord.arab;

    setState(() {
      _isAnswered = true;
    });

    if (isCorrect) {
      final comboBonus = _combo * 5;
      final totalXp = 15 + comboBonus;
      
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

    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted && !_isAnswered) {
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
                  color: _score >= 100 ? Colors.amber.shade100 : Colors.blue.shade100,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _score >= 100 ? '🏆' : '✏️',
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
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _score >= 100 ? Colors.amber.shade50 : Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _score >= 100 ? Colors.amber : Colors.green),
              ),
              child: Text(
                _score >= 100 
                  ? '🌟 Luar biasa! Ejaanmu sempurna!' 
                  : _score >= 50 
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
                      MaterialPageRoute(builder: (_) => const QuizSpellingPage()),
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
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.orange.shade700,
              Colors.orange.shade600,
              Colors.amber.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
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
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.orange.shade50,
                  Colors.orange.shade100,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange.shade200, width: 2),
            ),
            child: Column(
              children: [
                Text(
                  'Susun huruf berikut:',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _currentWord.indo,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_currentWord.image != null && _currentWord.image!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    _currentWord.image!,
                    style: const TextStyle(fontSize: 48),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Answer display
          _buildAnswerDisplay(),
          const SizedBox(height: 24),
          // Scrambled letters
          Expanded(
            child: Center(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: List.generate(_scrambledLetters.length, (index) {
                  return _buildLetterButton(_scrambledLetters[index], index, true);
                }),
              ),
            ),
          ),
          // Reset button
          if (_selectedLetters.isNotEmpty && !_isAnswered)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _scrambledLetters.addAll(_selectedLetters);
                  _selectedLetters.clear();
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Ulangi'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.orange.shade700,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAnswerDisplay() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ...List.generate(_currentWord.arab.length, (index) {
            if (index < _selectedLetters.length) {
              final letter = _selectedLetters[index];
              final isCorrect = _isAnswered && letter == _currentWord.arab[index];
              final isWrong = _isAnswered && !isCorrect;
              
              return Container(
                width: 50,
                height: 60,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: isWrong
                      ? Colors.red.shade100
                      : isCorrect
                          ? Colors.green.shade100
                          : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isWrong
                        ? Colors.red
                        : isCorrect
                            ? Colors.green
                            : Colors.grey.shade300,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isWrong
                          ? Colors.red.shade700
                          : isCorrect
                              ? Colors.green.shade700
                              : Colors.grey.shade800,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ),
              );
            } else {
              return Container(
                width: 50,
                height: 60,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300, width: 2),
                ),
              );
            }
          }),
        ],
      ),
    );
  }

  Widget _buildLetterButton(String letter, int index, bool isScrambled) {
    return InkWell(
      onTap: () => isScrambled ? _selectLetter(index) : _deselectLetter(index),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 60,
        height: 70,
        decoration: BoxDecoration(
          color: isScrambled ? Colors.white : Colors.orange.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isScrambled ? Colors.grey.shade300 : Colors.orange.shade400,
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
            letter,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF059669),
            ),
            textDirection: TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}
