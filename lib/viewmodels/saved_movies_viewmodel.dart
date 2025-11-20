/**
 * Created by TARUN PAL
 */

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/movie.dart';
import '../repositories/movie_repository.dart';

class SavedMoviesViewModel extends ChangeNotifier {
  final MovieRepository _repository;
  late final StreamSubscription<void> _bookmarkSubscription;

  SavedMoviesViewModel(this._repository) {
    _loadBookmarkedMovies();
    _bookmarkSubscription = _repository.bookmarkUpdates.listen((_) {
      _loadBookmarkedMovies();
    });
  }

  List<Movie> _bookmarkedMovies = [];
  bool _isLoading = true;
  String? _error;
  bool _isClearing = false;

  List<Movie> get bookmarkedMovies => _bookmarkedMovies;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isClearing => _isClearing;

  Future<void> _loadBookmarkedMovies() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bookmarkedMovies = await _repository.getBookmarkedMovies();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await _loadBookmarkedMovies();
  }

  Future<void> removeBookmark(int movieId) async {
    try {
      await _repository.removeBookmark(movieId);
      _bookmarkedMovies.removeWhere((movie) => movie.id == movieId);
      notifyListeners();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> clearAllBookmarks() async {
    _isClearing = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.clearAllBookmarks();
      _bookmarkedMovies = [];
    } catch (e) {
      _error = e.toString();
    } finally {
      _isClearing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _bookmarkSubscription.cancel();
    super.dispose();
  }
}

