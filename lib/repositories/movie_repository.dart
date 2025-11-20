/**
 * Created by TARUN PAL
 */

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/movie.dart';
import '../models/movie_details.dart';
import '../models/movie_credits.dart';
import '../models/movie_video.dart';
import '../models/movie_review.dart';
import '../services/api_service.dart';
import '../database/database_helper.dart';
import '../config/api_config.dart';

class MovieRepository {
  final ApiService _apiService;
  final DatabaseHelper _databaseHelper;
  final Connectivity _connectivity;
  final StreamController<void> _bookmarkController =
      StreamController<void>.broadcast();

  MovieRepository({
    required ApiService apiService,
    required DatabaseHelper databaseHelper,
    required Connectivity connectivity,
  }) : _apiService = apiService,
       _databaseHelper = databaseHelper,
       _connectivity = connectivity;

  Stream<void> get bookmarkUpdates => _bookmarkController.stream;

  Future<bool> _hasInternetConnection() async {
    final result = await _connectivity.checkConnectivity();
    return result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi;
  }

  Future<List<Movie>> getTrendingMovies() async {
    return _getMoviesFromCategory(
      category: 'trending',
      fetcher: () async {
        final response = await _apiService.getTrendingMovies(ApiConfig.apiKey);
        return response.results;
      },
    );
  }

  Future<List<Movie>> getNowPlayingMovies() async {
    return _getMoviesFromCategory(
      category: 'now_playing',
      fetcher: () async {
        final response = await _apiService.getNowPlayingMovies(
          ApiConfig.apiKey,
          1,
        );
        return response.results;
      },
    );
  }

  Future<MovieDetails> getMovieDetails(int movieId) async {
    final hasInternet = await _hasInternetConnection();

    if (hasInternet) {
      try {
        final details =
            await _apiService.getMovieDetails(movieId, ApiConfig.apiKey);
        await _databaseHelper.insertMovies(
          [_mapDetailsToMovie(details)],
          'details',
        );
        return details;
      } catch (e) {
        final movie = await _databaseHelper.getMovieById(movieId);
        if (movie != null) {
          return MovieDetails(
            id: movie.id,
            title: movie.title,
            overview: movie.overview,
            posterPath: movie.posterPath,
            backdropPath: movie.backdropPath,
            releaseDate: movie.releaseDate,
            voteAverage: movie.voteAverage,
            voteCount: movie.voteCount,
            popularity: movie.popularity,
          );
        }
        rethrow;
      }
    } else {
      final movie = await _databaseHelper.getMovieById(movieId);
      if (movie != null) {
        return MovieDetails(
          id: movie.id,
          title: movie.title,
          overview: movie.overview,
          posterPath: movie.posterPath,
          backdropPath: movie.backdropPath,
          releaseDate: movie.releaseDate,
          voteAverage: movie.voteAverage,
          voteCount: movie.voteCount,
          popularity: movie.popularity,
        );
      }
      throw Exception('Movie not found in database');
    }
  }

  Future<List<Movie>> searchMovies(String query) async {
    if (query.isEmpty) return [];

    try {
      final hasInternet = await _hasInternetConnection();

      if (hasInternet) {
        try {
          final response = await _apiService.searchMovies(
            ApiConfig.apiKey,
            query,
            1,
          );
          if (response.results.isNotEmpty) {
            await _databaseHelper.insertMovies(response.results, 'search');
          }
          return response.results;
        } catch (e) {
          final allMovies = await _databaseHelper.getMoviesByCategory('search');
          return allMovies
              .where(
                (movie) =>
                    movie.title.toLowerCase().contains(query.toLowerCase()),
              )
              .toList();
        }
      } else {
        final allMovies = await _databaseHelper.getMoviesByCategory('search');
        return allMovies
            .where(
              (movie) =>
                  movie.title.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }
    } catch (e) {
      try {
        final allMovies = await _databaseHelper.getMoviesByCategory('search');
        return allMovies
            .where(
              (movie) => movie.title.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      } catch (_) {
        return [];
      }
    }
  }

  Future<List<CastMember>> getMovieCast(int movieId) async {
    try {
      final credits =
          await _apiService.getMovieCredits(movieId, ApiConfig.apiKey);
      return credits.cast;
    } catch (_) {
      return [];
    }
  }

  Future<List<MovieVideo>> getMovieVideos(int movieId) async {
    try {
      final response =
          await _apiService.getMovieVideos(movieId, ApiConfig.apiKey);
      return response.results;
    } catch (_) {
      return [];
    }
  }

  Future<List<MovieReview>> getMovieReviews(int movieId) async {
    try {
      final response =
          await _apiService.getMovieReviews(movieId, ApiConfig.apiKey, 1);
      return response.results;
    } catch (_) {
      return [];
    }
  }

  Future<List<Movie>> getSimilarMovies(int movieId) async {
    try {
      final response =
          await _apiService.getSimilarMovies(movieId, ApiConfig.apiKey, 1);
      return response.results;
    } catch (_) {
      return [];
    }
  }

  Future<void> bookmarkMovie(MovieDetails details) async {
    final lightweight = _mapDetailsToMovie(details);
    await _databaseHelper.insertMovies(
      [lightweight],
      'bookmarked',
    );
    await _databaseHelper.bookmarkMovie(details.id);
    _bookmarkController.add(null);
  }

  Future<void> removeBookmark(int movieId) async {
    await _databaseHelper.removeBookmark(movieId);
    _bookmarkController.add(null);
  }

  Future<bool> isBookmarked(int movieId) async {
    return await _databaseHelper.isBookmarked(movieId);
  }

  Future<List<Movie>> getBookmarkedMovies() async {
    return await _databaseHelper.getBookmarkedMovies();
  }

  Future<void> clearAllBookmarks() async {
    await _databaseHelper.clearAllBookmarks();
    _bookmarkController.add(null);
  }

  Future<List<Movie>> _getMoviesFromCategory({
    required String category,
    required Future<List<Movie>> Function() fetcher,
  }) async {
    Future<List<Movie>> _fetchAndCache() async {
      final fetched = await fetcher();
      if (fetched.isNotEmpty) {
        await _databaseHelper.clearCategory(category);
        await _databaseHelper.insertMovies(fetched, category);
      }
      return fetched;
    }

    List<Movie> remoteMovies = [];
    bool remoteAttempted = false;

    try {
      final hasInternet = await _hasInternetConnection();
      if (hasInternet) {
        remoteAttempted = true;
        remoteMovies = await _fetchAndCache();
      }
    } catch (_) {
      remoteAttempted = true;
    }

    final cached = await _databaseHelper.getMoviesByCategory(category);
    if (cached.isNotEmpty) {
      return cached;
    }

    if (!remoteAttempted) {
      try {
        remoteAttempted = true;
        remoteMovies = await _fetchAndCache();
      } catch (_) {}
    }

    if (remoteMovies.isNotEmpty) {
      return remoteMovies;
    }

    return [];
  }

  Movie _mapDetailsToMovie(MovieDetails details) {
    return Movie(
      id: details.id,
      title: details.title,
      overview: details.overview,
      posterPath: details.posterPath,
      backdropPath: details.backdropPath,
      releaseDate: details.releaseDate,
      voteAverage: details.voteAverage,
      voteCount: details.voteCount,
      popularity: details.popularity,
    );
  }

  void dispose() {
    _bookmarkController.close();
  }
}
