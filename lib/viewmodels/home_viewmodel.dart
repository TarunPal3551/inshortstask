/**
 * Created by TARUN PAL
 */

import 'package:flutter/foundation.dart';
import '../models/movie.dart';
import '../repositories/movie_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final MovieRepository _repository;

  HomeViewModel(this._repository) {
    _loadMovies();
  }

  List<Movie> _trendingMovies = [];
  List<Movie> _nowPlayingMovies = [];
  bool _isLoading = true;
  String? _error;

  List<Movie> get trendingMovies => _trendingMovies;
  List<Movie> get nowPlayingMovies => _nowPlayingMovies;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> _loadMovies() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final trending = await _repository.getTrendingMovies();
      final nowPlaying = await _repository.getNowPlayingMovies();

      _trendingMovies = trending;
      _nowPlayingMovies = nowPlaying;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await _loadMovies();
  }
}

