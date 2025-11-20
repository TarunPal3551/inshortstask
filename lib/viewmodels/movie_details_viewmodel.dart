/**
 * Created by TARUN PAL
 */

import 'package:flutter/foundation.dart';
import '../models/movie_details.dart';
import '../models/movie_credits.dart';
import '../models/movie_video.dart';
import '../models/movie_review.dart';
import '../models/movie.dart';
import '../repositories/movie_repository.dart';

class MovieDetailsViewModel extends ChangeNotifier {
  final MovieRepository _repository;
  final int movieId;

  MovieDetailsViewModel(this._repository, this.movieId) {
    _loadMovieDetails();
    _checkBookmarkStatus();
  }

  MovieDetails? _movieDetails;
  bool _isLoading = true;
  bool _isExtrasLoading = true;
  bool _isBookmarked = false;
  String? _error;
  List<CastMember> _cast = [];
  List<MovieVideo> _videos = [];
  List<MovieReview> _reviews = [];
  List<Movie> _similarMovies = [];

  MovieDetails? get movieDetails => _movieDetails;
  bool get isLoading => _isLoading;
  bool get isExtrasLoading => _isExtrasLoading;
  bool get isBookmarked => _isBookmarked;
  String? get error => _error;
  List<CastMember> get cast => _cast;
  List<MovieReview> get reviews => _reviews;
  List<Movie> get similarMovies => _similarMovies;

  MovieVideo? get trailer {
    if (_videos.isEmpty) return null;
    return _videos.firstWhere(
      (video) => video.type.toLowerCase() == 'trailer' && video.isYouTube,
      orElse: () => _videos.firstWhere(
        (video) => video.isYouTube,
        orElse: () => _videos.first,
      ),
    );
  }

  Future<void> _loadMovieDetails() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _movieDetails = await _repository.getMovieDetails(movieId);
      _error = null;
      _loadExtras();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _checkBookmarkStatus() async {
    _isBookmarked = await _repository.isBookmarked(movieId);
    notifyListeners();
  }

  Future<void> _loadExtras() async {
    _isExtrasLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getMovieCast(movieId),
        _repository.getMovieVideos(movieId),
        _repository.getMovieReviews(movieId),
        _repository.getSimilarMovies(movieId),
      ]);

      _cast = results[0] as List<CastMember>;
      _videos = results[1] as List<MovieVideo>;
      _reviews = results[2] as List<MovieReview>;
      _similarMovies = results[3] as List<Movie>;
    } catch (_) {
      _cast = [];
      _videos = [];
      _reviews = [];
      _similarMovies = [];
    } finally {
      _isExtrasLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleBookmark() async {
    if (_movieDetails == null) return _isBookmarked;

    try {
      if (_isBookmarked) {
        await _repository.removeBookmark(movieId);
        _isBookmarked = false;
      } else {
        await _repository.bookmarkMovie(_movieDetails!);
        _isBookmarked = true;
      }
      notifyListeners();
    } catch (e) {
      rethrow;
    }

    return _isBookmarked;
  }
}

