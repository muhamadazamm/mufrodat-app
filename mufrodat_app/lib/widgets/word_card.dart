import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/word.dart';
import '../providers/progress_provider.dart';
import '../providers/voice_provider.dart';

class WordCard extends StatefulWidget {
  final Word word;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final bool isFavorite;

  const WordCard({
    super.key,
    required this.word,
    required this.onTap,
    required this.onFavorite,
    required this.isFavorite,
  });

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard> {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() {
    final voiceProvider = Provider.of<VoiceProvider>(context, listen: false);
    _flutterTts.setLanguage(voiceProvider.selectedVoice);
    _flutterTts.setPitch(1.0);
    _flutterTts.setSpeechRate(0.4);
    _flutterTts.setVolume(1.0);

    _flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _isSpeaking = false;
        });
      }
    });
  }

  Future<void> _speak() async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      if (mounted) {
        setState(() {
          _isSpeaking = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isSpeaking = true;
      });
    }
    
    final voiceProvider = Provider.of<VoiceProvider>(context, listen: false);
    await _flutterTts.setLanguage(voiceProvider.selectedVoice);
    if (voiceProvider.selectedVoice == 'ar-SA') {
      await _flutterTts.speak(widget.word.arab);
    } else {
      await _flutterTts.speak(widget.word.eng);
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  // Color mapping for categories
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Benda':
        return Colors.blue;
      case 'Hewan':
        return Colors.orange;
      case 'Kata Kerja':
        return Colors.green;
      case 'Keluarga':
        return Colors.purple;
      case 'Warna':
        return Colors.red;
      case 'Sifat':
        return Colors.teal;
      case 'Angka':
        return Colors.indigo;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor(widget.word.category);
    final progressProvider = context.watch<ProgressProvider>();
    final isBookmarked = progressProvider.isBookmarked(widget.word.key);

    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: categoryColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                categoryColor.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              // Header with category badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      widget.word.category,
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                        color: categoryColor,
                      ),
                    ),
                  ),
                  // Bookmark button
                  InkWell(
                    onTap: () {
                      final newIsBookmarked = !progressProvider.isBookmarked(widget.word.key);
                      progressProvider.toggleBookmark(widget.word.key, wordArab: widget.word.arab);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            newIsBookmarked ? 'Disimpan ke bookmark' : 'Dihapus dari bookmark',
                          ),
                          backgroundColor: newIsBookmarked ? Colors.green : Colors.orange,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          duration: const Duration(milliseconds: 1500),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isBookmarked
                            ? Colors.red.shade50
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: isBookmarked ? Colors.red : Colors.grey.shade400,
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Image/Emoji - Compact display
              Container(
                width: double.infinity,
                height: 48,
                margin: const EdgeInsets.symmetric(vertical: 2),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: categoryColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.word.image ?? '📖',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 40),
                    ),
                  ),
                ),
              ),
              // Arabic text
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.word.arab,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: _speak,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _isSpeaking
                            ? Colors.green.shade100
                            : Colors.green.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _isSpeaking
                              ? Colors.green.shade700
                              : Colors.green.shade300,
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        _isSpeaking
                            ? Icons.volume_up
                            : Icons.volume_up_outlined,
                        color: _isSpeaking
                            ? Colors.green.shade700
                            : Colors.green.shade600,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Translations
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.word.indo,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.word.eng,
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
