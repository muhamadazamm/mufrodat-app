import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../../providers/voice_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../widgets/exit_confirm_dialog.dart';
import '../quiz/quiz_home_page.dart';

class MuhadasahContent extends StatefulWidget {
  const MuhadasahContent({super.key});

  @override
  State<MuhadasahContent> createState() => _MuhadasahContentState();
}

class _MuhadasahContentState extends State<MuhadasahContent> with TickerProviderStateMixin {
  final FlutterTts _flutterTts = FlutterTts();
  String _selectedCategory = 'Semua';
  String _playingId = '';

  // Data percakapan lengkap per kategori
  final Map<String, List<Map<String, dynamic>>> _conversationsByCategory = {
    'Dasar': [
      {
        'id': 1,
        'title': 'Perkenalan',
        'icon': '🤝',
        'dialogs': [
          {'arab': 'السَّلَامُ عَلَيْكُمْ', 'trans': 'Assalamu\'alaikum', 'indo': 'Semoga keselamatan atas kalian', 'eng': 'Peace be upon you'},
          {'arab': 'وَعَلَيْكُمُ السَّلَامُ', 'trans': 'Wa\'alaikumussalam', 'indo': 'Dan semoga keselamatan juga atas kalian', 'eng': 'And upon you, peace'},
          {'arab': 'مَا اسْمُكَ؟', 'trans': 'Ma ismuka?', 'indo': 'Siapa namamu?', 'eng': 'What is your name?'},
          {'arab': 'اِسْمِيْ أَحْمَدُ', 'trans': 'Ismi Ahmad', 'indo': 'Namaku Ahmad', 'eng': 'My name is Ahmad'},
          {'arab': 'تَشَرَّفْنَا', 'trans': 'Tasyarrafna', 'indo': 'Senang bertemu denganmu', 'eng': 'Nice to meet you'},
        ],
      },
      // ... (rest of the data with 'eng' field)
    ],
    'Pendidikan': [
      {
        'id': 7,
        'title': 'Di Kelas',
        'icon': '📚',
        'dialogs': [
          {'arab': 'هَلْ تَفْهَمُ الدَّرْسَ؟', 'trans': 'Hal tafhamu ad-darsa?', 'indo': 'Apakah kamu paham pelajaran?', 'eng': 'Do you understand the lesson?'},
          {'arab': 'نَعَمْ، أَفْهَمُ', 'trans': 'Na\'am, afhamu', 'indo': 'Ya, aku paham', 'eng': 'Yes, I understand'},
          {'arab': 'مَا هُوَ وَاجِبُ الْيَوْمِ؟', 'trans': 'Ma huwa wajibul yaumi?', 'indo': 'Apa tugas hari ini?', 'eng': 'What is today\'s assignment?'},
          {'arab': 'وَاجِبُنَا قِرَاءَةُ الدَّرْسِ', 'trans': 'Wajibuna qira\'atu ad-darsi', 'indo': 'Tugas kita membaca pelajaran', 'eng': 'Our assignment is to read the lesson'},
          {'arab': 'مَتَى يَجِبُ أَنْ نُسَلِّمَ؟', 'trans': 'Mata yajibu an nusallima?', 'indo': 'Kapan kita harus mengumpulkan?', 'eng': 'When should we submit it?'},
        ],
      },
    ],
    'Transaksi': [
      {
        'id': 13,
        'title': 'Di Pasar',
        'icon': '🛒',
        'dialogs': [
          {'arab': 'بِكَمْ هَذَا؟', 'trans': 'Bikam hadza?', 'indo': 'Berapa harga ini?', 'eng': 'How much is this?'},
          {'arab': 'بِخَمْسَةِ رَيَالَاتٍ', 'trans': 'Bikhamsati riyalat', 'indo': '5 Riyal', 'eng': 'Five riyals'},
          {'arab': 'هَذَا غَالٍ جِدًّا', 'trans': 'Hadza ghalin jiddan', 'indo': 'Ini mahal sekali', 'eng': 'This is very expensive'},
          {'arab': 'هَذَا رَخِيْصٌ', 'trans': 'Hadza rakhisun', 'indo': 'Ini murah', 'eng': 'This is cheap'},
          {'arab': 'سَآخُذُهُ', 'trans': 'Sa\'akhudzu', 'indo': 'Saya akan membelinya', 'eng': 'I will take it'},
        ],
      },
    ],
    'Sosial': [
      {
        'id': 19,
        'title': 'Mengundang',
        'icon': '🤗',
        'dialogs': [
          {'arab': 'هَلْ تُرِيْدُ أَنْ تَذْهَبَ مَعِيْ؟', 'trans': 'Hal turidu an tadzhaba ma\'i?', 'indo': 'Apakah kamu ingin pergi denganku?', 'eng': 'Do you want to go with me?'},
          {'arab': 'نَعَمْ، بِكُلِّ سُرُوْرٍ', 'trans': 'Na\'am, bikulli sururin', 'indo': 'Ya, dengan senang hati', 'eng': 'Yes, with pleasure'},
          {'arab': 'مَتَى نَلْتَقِيْ؟', 'trans': 'Mata naltaqi?', 'indo': 'Kapan kita bertemu?', 'eng': 'When shall we meet?'},
          {'arab': 'نَلْتَقِيْ غَدًا صَبَاحًا', 'trans': 'Naltaqi ghadan shabahan', 'indo': 'Kita bertemu besok pagi', 'eng': 'We meet tomorrow morning'},
          {'arab': 'أَيْنَ مَكَانُ الِاجْتِمَاعِ؟', 'trans': 'Aina makanu al-ijtima\'i?', 'indo': 'Di mana tempat pertemuan?', 'eng': 'Where is the meeting place?'},
        ],
      },
    ],
    'Sehari-hari': [
      {
        'id': 25,
        'title': 'Menanyakan Waktu',
        'icon': '⏰',
        'dialogs': [
          {'arab': 'كَمِ السَّاعَةُ؟', 'trans': 'Kami as-sa\'atu?', 'indo': 'Jam berapa sekarang?', 'eng': 'What time is it?'},
          {'arab': 'السَّاعَةُ الْعَاشِرَةُ', 'trans': 'As-sa\'atu al-\'asyirah', 'indo': 'Sekarang jam 10', 'eng': 'It is 10 o\'clock'},
          {'arab': 'هَلْ أَنْتَ مُتَأَخِّرٌ؟', 'trans': 'Hal anta muta\'akhkhirun?', 'indo': 'Apakah kamu terlambat?', 'eng': 'Are you late?'},
          {'arab': 'نَعَمْ، عَلَيَّ أَنْ أَذْهَبَ', 'trans': 'Na\'am, \'alayya an adzhaba', 'indo': 'Ya, saya harus pergi', 'eng': 'Yes, I have to go'},
          {'arab': 'إِلَى اللِّقَاءِ', 'trans': 'Ila al-liqa\'i', 'indo': 'Sampai jumpa', 'eng': 'Goodbye'},
        ],
      },
    ],
    'Sopan Santun': [
      {
        'id': 31,
        'title': 'Salam',
        'icon': '👋',
        'dialogs': [
          {'arab': 'السَّلَامُ عَلَيْكُمْ', 'trans': 'Assalamu\'alaikum', 'indo': 'Semoga keselamatan atas kalian', 'eng': 'Peace be upon you'},
          {'arab': 'وَعَلَيْكُمُ السَّلَامُ وَرَحْمَةُ اللَّهِ', 'trans': 'Wa\'alaikumussalam warahmatullah', 'indo': 'Dan semoga keselamatan dan rahmat Allah atas kalian', 'eng': 'And upon you, peace and mercy of Allah'},
          {'arab': 'كَيْفَ حَالُكُمْ؟', 'trans': 'Kaifa halukum?', 'indo': 'Apa kabar kalian?', 'eng': 'How are you?'},
          {'arab': 'بِخَيْرٍ، شُكْرًا لِلَّهِ', 'trans': 'Bikhairin, syukran lillah', 'indo': 'Baik, Alhamdulillah', 'eng': 'Fine, thanks to Allah'},
          {'arab': 'فِيْ حِفْظِ اللَّهِ', 'trans': 'Fi hifzillah', 'indo': 'Dalam perlindungan Allah', 'eng': 'In Allah\'s protection'},
        ],
      },
    ],
  };

  List<String> get _categories => ['Semua', ..._conversationsByCategory.keys];

  List<Map<String, dynamic>> get _filteredConversations {
    if (_selectedCategory == 'Semua') {
      return _conversationsByCategory.values.expand((x) => x).toList();
    }
    return _conversationsByCategory[_selectedCategory] ?? [];
  }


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
    _flutterTts.setCompletionHandler(() {
      if(mounted) {
        setState(() {
          _playingId = '';
        });
      }
    });
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> _playAudio(String arabic, String english, String id) async {
    if (_playingId == id) {
      await _flutterTts.stop();
      setState(() => _playingId = '');
      return;
    }
    setState(() => _playingId = id);
    final voiceProvider = Provider.of<VoiceProvider>(context, listen: false);
    await _flutterTts.setLanguage(voiceProvider.selectedVoice);
    if (voiceProvider.selectedVoice == 'ar-SA') {
      await _flutterTts.speak(arabic);
    } else {
      await _flutterTts.speak(english);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        showExitConfirmDialog(context);
      },
      child: _buildLearnMode(),
    );
  }

  Widget _buildLearnMode() {
    final quizProvider = Provider.of<QuizProvider>(context);
    return SingleChildScrollView(
      child: Column(
        children: [
          // Header dengan title dan stats
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.blue.shade700,
                  Colors.blue.shade600,
                ],
              ),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              children: [
                // Title horizontal
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text('🗣️', style: TextStyle(fontSize: 40)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Muhadasah',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Praktik Percakapan Bahasa Arab',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                 // Level Dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButton<String>(
                    value: quizProvider.selectedLevel,
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        quizProvider.setLevel(newValue);
                      }
                    },
                    items: <String>['easy', 'medium', 'hard']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                // Tombol Latihan & Quiz
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QuizHomePage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.school),
                        label: const Text('Latihan'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.blue.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QuizHomePage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.games),
                        label: const Text('Quiz'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white30),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatChip('💬', '${_filteredConversations.length}', 'Percakapan'),
                    _buildStatChip('📚', '${_categories.length - 1}', 'Kategori'),
                    _buildStatChip('⭐', 'Interaktif', 'Mode'),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Categories
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((category) {
                  final isSelected = category == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() => _selectedCategory = category);
                      },
                      backgroundColor: Colors.white,
                      selectedColor: Colors.blue.shade100,
                      checkmarkColor: Colors.blue.shade700,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.blue.shade700 : Colors.grey.shade600,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? Colors.blue.shade700 : Colors.grey.shade300,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Result info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: Colors.grey.shade500),
                const SizedBox(width: 8),
                Text(
                  '${_filteredConversations.length} percakapan',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                if (_selectedCategory != 'Semua') ...[
                  Text(
                    ' dalam "$_selectedCategory"',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Conversation List
          Column(
            children: List.generate(_filteredConversations.length, (index) {
              final conv = _filteredConversations[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildConversationCard(conv),
                ),
              );
            }),
          ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildStatChip(String icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversationCard(Map<String, dynamic> conv) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade50, Colors.blue.shade100],
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(conv['icon'], style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        conv['title'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(conv['dialogs'] as List).length} dialog',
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
          ),
          // Dialog list
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: List.generate((conv['dialogs'] as List).length, (index) {
                final dialog = conv['dialogs'][index];
                final isEven = index % 2 == 0;
                final isPlaying = _playingId == '${conv['id']}_$index';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isEven) ...[
                        Expanded(
                          child: _buildDialogBubble(
                            dialog,
                            isPlaying: isPlaying,
                            isEven: true,
                            onTap: () => _playAudio(
                              dialog['arab'],
                              dialog['eng'] ?? '',
                              '${conv['id']}_$index',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _buildPlayButton(
                          isPlaying: isPlaying,
                          onTap: () => _playAudio(
                            dialog['arab'],
                            dialog['eng'] ?? '',
                            '${conv['id']}_$index',
                          ),
                        ),
                      ] else ...[
                        _buildPlayButton(
                          isPlaying: isPlaying,
                          onTap: () => _playAudio(
                            dialog['arab'],
                            dialog['eng'] ?? '',
                            '${conv['id']}_$index',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDialogBubble(
                            dialog,
                            isPlaying: isPlaying,
                            isEven: false,
                            onTap: () => _playAudio(
                              dialog['arab'],
                              dialog['eng'] ?? '',
                              '${conv['id']}_$index',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogBubble(
    Map<String, dynamic> dialog, {
    required bool isPlaying,
    required bool isEven,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isEven ? Colors.blue.shade50 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPlaying ? Colors.blue.shade400 : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dialog['arab'],
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900,
              ),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: 8),
            Text(
              dialog['trans'],
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              dialog['indo'],
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayButton({required bool isPlaying, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isPlaying ? Colors.blue.shade100 : Colors.grey.shade100,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isPlaying ? Icons.pause : Icons.play_arrow,
          color: isPlaying ? Colors.blue.shade700 : Colors.grey.shade700,
          size: 24,
        ),
      ),
    );
  }
}
