// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovieReviewResponse _$MovieReviewResponseFromJson(
        Map<String, dynamic> json) =>
    MovieReviewResponse(
      results: (json['results'] as List<dynamic>)
          .map((e) => MovieReview.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MovieReviewResponseToJson(
        MovieReviewResponse instance) =>
    <String, dynamic>{
      'results': instance.results,
    };

MovieReview _$MovieReviewFromJson(Map<String, dynamic> json) => MovieReview(
      id: json['id'] as String,
      author: json['author'] as String,
      authorDetails: MovieReviewAuthorDetails.fromJson(
          json['author_details'] as Map<String, dynamic>),
      content: json['content'] as String,
      createdAt: json['created_at'] as String,
    );

Map<String, dynamic> _$MovieReviewToJson(MovieReview instance) =>
    <String, dynamic>{
      'id': instance.id,
      'author': instance.author,
      'author_details': instance.authorDetails,
      'content': instance.content,
      'created_at': instance.createdAt,
    };

MovieReviewAuthorDetails _$MovieReviewAuthorDetailsFromJson(
        Map<String, dynamic> json) =>
    MovieReviewAuthorDetails(
      name: json['name'] as String?,
      username: json['username'] as String,
      rating: (json['rating'] as num?)?.toDouble(),
      avatarPath: json['avatar_path'] as String?,
    );

Map<String, dynamic> _$MovieReviewAuthorDetailsToJson(
        MovieReviewAuthorDetails instance) =>
    <String, dynamic>{
      'name': instance.name,
      'username': instance.username,
      'rating': instance.rating,
      'avatar_path': instance.avatarPath,
    };


