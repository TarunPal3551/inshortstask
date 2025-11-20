/**
 * Created by TARUN PAL
 */

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/movie.dart';
import '../repositories/movie_repository.dart';
import '../services/search_history_service.dart';

class SearchViewModel extends ChangeNotifier {
  final MovieRepository _repository;
  final SearchHistoryService _historyService;
  Timer? _debounceTimer;

  SearchViewModel(this._repository, this._historyService) {
    _loadHistory();
  }

  List<Movie> _searchResults = [];
  bool _isSearching = false;
  String _query = '';
  String? _error;
  List<String> _history = [];

  List<Movie> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  String get query => _query;
  String? get error => _error;
  List<String> get history => List.unmodifiable(_history);
  String? get lastQuery => _history.isNotEmpty ? _history.first : null;

  void onQueryChanged(String query) {
    _query = query;
    _error = null;
    _debounceTimer?.cancel();
    
    if (query.isEmpty) {
      _searchResults = [];
      _isSearching = false;
      _error = null;
      notifyListeners();
      return;
    }

    final trimmedQuery = query.trim();
    if (trimmedQuery.length < 2) {
      _searchResults = [];
      _isSearching = false;
      _error = null;
      notifyListeners();
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (trimmedQuery.isNotEmpty && trimmedQuery.length >= 2) {
        _performSearch(trimmedQuery, saveToHistory: false);
      }
    });
    
    notifyListeners();
  }

  Future<void> _performSearch(String query, {bool saveToHistory = false}) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      _searchResults = [];
      _isSearching = false;
      _error = null;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _error = null;
    notifyListeners();

    try {
      final results = await _repository.searchMovies(trimmedQuery);
      _searchResults = results;
      _error = null;
      
      if (saveToHistory && trimmedQuery.length >= 2) {
        await _historyService.addQuery(trimmedQuery);
        _refreshHistory();
      }
    } catch (e) {
      _searchResults = [];
      _error = 'Failed to search: ${e.toString()}';
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _query = '';
    _searchResults = [];
    _isSearching = false;
    _error = null;
    _debounceTimer?.cancel();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await _historyService.clearHistory();
    _refreshHistory();
  }

  Future<void> removeHistoryItem(String query) async {
    await _historyService.removeQuery(query);
    _refreshHistory();
  }

  Future<void> submitQuery(String query) async {
    _query = query.trim();
    _error = null;
    notifyListeners();
    _debounceTimer?.cancel();

    if (_query.isEmpty) {
      _searchResults = [];
      _isSearching = false;
      _error = null;
      notifyListeners();
      return;
    }

    await _performSearch(_query, saveToHistory: _query.length >= 2);
  }

  void _loadHistory() {
    _history = _historyService.getHistory();
    notifyListeners();
  }

  void _refreshHistory() {
    _history = _historyService.getHistory();
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

