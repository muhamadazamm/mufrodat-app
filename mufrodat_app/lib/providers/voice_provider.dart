import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VoiceProvider with ChangeNotifier {
  String _selectedVoice = 'ar-SA'; // Default to Arabic
  static const String _voiceKey = 'selected_voice';
  bool _isLoading = true;

  String get selectedVoice => _selectedVoice;
  bool get isLoading => _isLoading;

  VoiceProvider() {
    _initVoice();
  }

  Future<void> _initVoice() async {
    await _loadVoice();
  }

  Future<void> _loadVoice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _selectedVoice = prefs.getString(_voiceKey) ?? 'ar-SA';
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading voice: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setVoice(String voice) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _selectedVoice = voice;
      await prefs.setString(_voiceKey, voice);
      notifyListeners();
    } catch (e) {
      debugPrint('Error setting voice: $e');
    }
  }
}
