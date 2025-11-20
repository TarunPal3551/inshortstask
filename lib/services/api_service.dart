/**
 * Created by TARUN PAL
 */

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/movie_response.dart';
import '../models/movie_details.dart';
import '../models/movie_credits.dart';
import '../models/movie_video.dart';
import '../models/movie_review.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: 'https://api.themoviedb.org/3/')
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  @GET('trending/movie/day')
  Future<MovieResponse> getTrendingMovies(
    @Query('api_key') String apiKey,
  );

  @GET('movie/now_playing')
  Future<MovieResponse> getNowPlayingMovies(
    @Query('api_key') String apiKey,
    @Query('page') int page,
  );

  @GET('movie/{id}')
  Future<MovieDetails> getMovieDetails(
    @Path('id') int movieId,
    @Query('api_key') String apiKey,
  );

  @GET('search/movie')
  Future<MovieResponse> searchMovies(
    @Query('api_key') String apiKey,
    @Query('query') String query,
    @Query('page') int page,
  );

  @GET('movie/{id}/credits')
  Future<MovieCredits> getMovieCredits(
    @Path('id') int movieId,
    @Query('api_key') String apiKey,
  );

  @GET('movie/{id}/videos')
  Future<MovieVideoResponse> getMovieVideos(
    @Path('id') int movieId,
    @Query('api_key') String apiKey,
  );

  @GET('movie/{id}/reviews')
  Future<MovieReviewResponse> getMovieReviews(
    @Path('id') int movieId,
    @Query('api_key') String apiKey,
    @Query('page') int page,
  );

  @GET('movie/{id}/similar')
  Future<MovieResponse> getSimilarMovies(
    @Path('id') int movieId,
    @Query('api_key') String apiKey,
    @Query('page') int page,
  );
}

