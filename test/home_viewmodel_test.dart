/**
 * Created by TARUN PAL
 */

import 'package:flutter_test/flutter_test.dart';
import 'package:inshortstask/models/movie.dart';
import 'package:inshortstask/viewmodels/home_viewmodel.dart';
import 'package:inshortstask/repositories/movie_repository.dart';
import 'package:inshortstask/services/api_service.dart';
import 'package:inshortstask/database/database_helper.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

void main() {
  group('HomeViewModel', () {
    late MovieRepository repository;
    late HomeViewModel viewModel;

    setUp(() {
      final dio = Dio();
      final apiService = ApiService(dio);
      final dbHelper = DatabaseHelper.instance;
      final connectivity = Connectivity();
      
      repository = MovieRepository(
        apiService: apiService,
        databaseHelper: dbHelper,
        connectivity: connectivity,
      );
    });

    test('should initialize with loading state', () {
      viewModel = HomeViewModel(repository);
      expect(viewModel.isLoading, true);
      expect(viewModel.trendingMovies.isEmpty, true);
      expect(viewModel.nowPlayingMovies.isEmpty, true);
    });

    test('should have correct getters', () {
      viewModel = HomeViewModel(repository);
      expect(viewModel.trendingMovies, isA<List<Movie>>());
      expect(viewModel.nowPlayingMovies, isA<List<Movie>>());
      expect(viewModel.isLoading, isA<bool>());
    });

    test('should be able to refresh data', () async {
      viewModel = HomeViewModel(repository);
      await viewModel.refresh();
      expect(viewModel.isLoading, false);
    });
  });
}

