import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/quote.dart';
import '../services/notification_service.dart';

class QuoteViewModel extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  
  List<Quote> _quotes = [];
  List<Quote> get quotes => _quotes;

  List<Quote> _filteredQuotes = [];
  List<Quote> get filteredQuotes => _filteredQuotes;

  Quote? _currentQuote;
  Quote? get currentQuote => _currentQuote;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String _errorMessage = "";
  String get errorMessage => _errorMessage;

  // Search and Category states
  String _searchQuery = "";
  String get searchQuery => _searchQuery;

  String _selectedCategory = "All";
  String get selectedCategory => _selectedCategory;

  List<String> _categories = ["All"];
  List<String> get categories => _categories;

  // Settings states persisted in SharedPreferences
  bool _isDarkMode = true;
  bool get isDarkMode => _isDarkMode;

  bool _notificationsEnabled = false;
  bool get notificationsEnabled => _notificationsEnabled;

  int _notificationHour = 8;
  int get notificationHour => _notificationHour;

  int _notificationMinute = 0;
  int get notificationMinute => _notificationMinute;

  QuoteViewModel() {
    _init();
  }

  Future<void> _init() async {
    await _loadSettings();
    await _loadQuotesFromAssets();
    await _notificationService.init();
    _updateDailyNotification();
  }

  // Load preferences from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool('isDarkMode') ?? true;
      _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? false;
      _notificationHour = prefs.getInt('notificationHour') ?? 8;
      _notificationMinute = prefs.getInt('notificationMinute') ?? 0;
      notifyListeners();
    } catch (e) {
      debugPrint("Failed to load settings: $e");
    }
  }

  // Save settings helpers
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', enabled);
    await _updateDailyNotification();
  }

  Future<void> updateNotificationTime(int hour, int minute) async {
    _notificationHour = hour;
    _notificationMinute = minute;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notificationHour', hour);
    await prefs.setInt('notificationMinute', minute);
    await _updateDailyNotification();
  }

  // Update notification schedule
  Future<void> _updateDailyNotification() async {
    if (_notificationsEnabled && _quotes.isNotEmpty) {
      final quote = getQuoteOfTheDay();
      await _notificationService.scheduleDailyNotification(
        id: 1,
        title: "Quote of the Day",
        body: '"${quote.quote}" — ${quote.author}',
        hour: _notificationHour,
        minute: _notificationMinute,
      );
    } else {
      await _notificationService.cancelAllNotifications();
    }
  }

  // Load quotes from assets JSON file
  Future<void> _loadQuotesFromAssets() async {
    _isLoading = true;
    _errorMessage = "";
    notifyListeners();

    try {
      final String jsonString = await rootBundle.loadString('assets/quotes.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      
      _quotes = jsonList.map((item) => Quote.fromJson(item)).toList();
      
      // Extract unique categories
      final uniqueCats = _quotes.map((q) => q.category).toSet().toList()..sort();
      _categories = ["All", ...uniqueCats];
      
      _applyFilters();
      
      // Select quote of the day on load
      _currentQuote = getQuoteOfTheDay();
      _isLoading = false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = "Failed to load quotes: $e";
      debugPrint(_errorMessage);
    }
    notifyListeners();
  }

  // Filter logic
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredQuotes = _quotes.where((quote) {
      final matchesSearch = quote.quote.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          quote.author.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesCategory = _selectedCategory == "All" || quote.category == _selectedCategory;
      
      return matchesSearch && matchesCategory;
    }).toList();
  }

  // Get daily quote based on the day of year (1-365)
  Quote getQuoteOfTheDay() {
    if (_quotes.isEmpty) {
      return Quote(
        id: 1,
        quote: "Talk is cheap. Show me the code.",
        author: "Linus Torvalds",
        category: "Philosophy",
      );
    }
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
    final index = (dayOfYear - 1) % _quotes.length;
    return _quotes[index];
  }

  // Set the visual display quote (either random or details view)
  void setDisplayQuote(Quote quote) {
    _currentQuote = quote;
    notifyListeners();
  }

  void setRandomQuote() {
    if (_filteredQuotes.isNotEmpty) {
      final random = Random();
      _currentQuote = _filteredQuotes[random.nextInt(_filteredQuotes.length)];
    } else if (_quotes.isNotEmpty) {
      final random = Random();
      _currentQuote = _quotes[random.nextInt(_quotes.length)];
    }
    notifyListeners();
  }
}
