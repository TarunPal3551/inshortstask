/**
 * Created by TARUN PAL
 */

import 'package:json_annotation/json_annotation.dart';

part 'movie_video.g.dart';

@JsonSerializable()
class MovieVideoResponse {
  final List<MovieVideo> results;

  MovieVideoResponse({required this.results});

  factory MovieVideoResponse.fromJson(Map<String, dynamic> json) =>
      _$MovieVideoResponseFromJson(json);
  Map<String, dynamic> toJson() => _$MovieVideoResponseToJson(this);
}

@JsonSerializable()
class MovieVideo {
  final String id;
  final String key;
  final String name;
  final String site;
  final String type;
  final bool official;

  MovieVideo({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
    required this.official,
  });

  bool get isYouTube => site.toLowerCase() == 'youtube';

  String get thumbnailUrl =>
      isYouTube ? 'https://img.youtube.com/vi/$key/0.jpg' : '';

  String get videoUrl =>
      isYouTube ? 'https://www.youtube.com/watch?v=$key' : '';

  factory MovieVideo.fromJson(Map<String, dynamic> json) =>
      _$MovieVideoFromJson(json);
  Map<String, dynamic> toJson() => _$MovieVideoToJson(this);
}


