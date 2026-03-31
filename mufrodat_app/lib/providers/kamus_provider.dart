import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/word.dart';
import '../services/notification_service.dart';

class KamusProvider with ChangeNotifier {
  List<Word> _words = [];
  List<Word> _favorites = [];
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  bool _isLoading = true;
  bool _notificationsEnabled = true;

  List<Word> get words => _words;
  List<Word> get favorites => _favorites;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  bool get notificationsEnabled => _notificationsEnabled;

  // Get all unique categories
  List<String> get categories {
    final categorySet = _words.map((w) => w.category).toSet();
    return ['Semua', ...categorySet];
  }

  List<Word> get filteredWords {
    var result = _words;

    // Filter by category first
    if (_selectedCategory != 'Semua') {
      result = result.where((word) => word.category == _selectedCategory).toList();
    }

    // Then filter by search query
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((word) =>
              word.key.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              word.indo.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              word.eng.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              word.arab.contains(_searchQuery))
          .toList();
    }

    return result;
  }

  Future<void> loadKamus() async {
    try {
      final String response =
          await rootBundle.loadString('assets/data/kamus.json');
      final data = json.decode(response) as Map<String, dynamic>;
      final wordsJson = data['words'] as List;
      _words = wordsJson.map((e) => Word.fromJson(e)).toList();
      _isLoading = false;
      await _loadFavorites();
      
      // Load notification preference
      final prefs = await SharedPreferences.getInstance();
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading kamus: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  bool isFavorite(String key) {
    return _favorites.any((word) => word.key == key);
  }

  Future<void> toggleFavorite(Word word) async {
    if (isFavorite(word.key)) {
      _favorites.removeWhere((w) => w.key == word.key);
      await _saveFavorites();
      
      // Show notification for removing favorite
      if (_notificationsEnabled) {
        NotificationService().showFavoriteNotification(
          wordArab: word.arab,
          isAdding: false,
        );
      }
    } else {
      _favorites.add(word);
      await _saveFavorites();
      
      // Show notification for adding favorite
      if (_notificationsEnabled) {
        NotificationService().showFavoriteNotification(
          wordArab: word.arab,
          isAdding: true,
        );
      }
    }
    notifyListeners();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteKeys = prefs.getStringList('favorites') ?? [];
    _favorites = _words.where((w) => favoriteKeys.contains(w.key)).toList();
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteKeys = _favorites.map((w) => w.key).toList();
    await prefs.setStringList('favorites', favoriteKeys);
  }

  void setNotificationsEnabled(bool enabled) {
    _notificationsEnabled = enabled;
  }
}
