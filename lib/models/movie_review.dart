/**
 * Created by TARUN PAL
 */

import 'package:json_annotation/json_annotation.dart';

part 'movie_review.g.dart';

@JsonSerializable()
class MovieReviewResponse {
  final List<MovieReview> results;

  MovieReviewResponse({required this.results});

  factory MovieReviewResponse.fromJson(Map<String, dynamic> json) =>
      _$MovieReviewResponseFromJson(json);
  Map<String, dynamic> toJson() => _$MovieReviewResponseToJson(this);
}

@JsonSerializable()
class MovieReview {
  final String id;
  final String author;
  @JsonKey(name: 'author_details')
  final MovieReviewAuthorDetails authorDetails;
  final String content;
  @JsonKey(name: 'created_at')
  final String createdAt;

  MovieReview({
    required this.id,
    required this.author,
    required this.authorDetails,
    required this.content,
    required this.createdAt,
  });

  factory MovieReview.fromJson(Map<String, dynamic> json) =>
      _$MovieReviewFromJson(json);
  Map<String, dynamic> toJson() => _$MovieReviewToJson(this);
}

@JsonSerializable()
class MovieReviewAuthorDetails {
  final String? name;
  final String username;
  final double? rating;
  @JsonKey(name: 'avatar_path')
  final String? avatarPath;

  MovieReviewAuthorDetails({
    this.name,
    required this.username,
    this.rating,
    this.avatarPath,
  });

  String get displayName => (name != null && name!.isNotEmpty) ? name! : username;

  String get avatarUrl {
    if (avatarPath == null) return '';
    if (avatarPath!.startsWith('/https')) {
      return avatarPath!.substring(1);
    }
    return 'https://image.tmdb.org/t/p/w185$avatarPath';
  }

  factory MovieReviewAuthorDetails.fromJson(Map<String, dynamic> json) =>
      _$MovieReviewAuthorDetailsFromJson(json);
  Map<String, dynamic> toJson() => _$MovieReviewAuthorDetailsToJson(this);
}


