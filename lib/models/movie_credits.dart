/**
 * Created by TARUN PAL
 */

import 'package:json_annotation/json_annotation.dart';

part 'movie_credits.g.dart';

@JsonSerializable()
class MovieCredits {
  final List<CastMember> cast;
  final List<CrewMember> crew;

  MovieCredits({
    required this.cast,
    required this.crew,
  });

  factory MovieCredits.fromJson(Map<String, dynamic> json) =>
      _$MovieCreditsFromJson(json);
  Map<String, dynamic> toJson() => _$MovieCreditsToJson(this);
}

@JsonSerializable()
class CastMember {
  final int id;
  final String name;
  final String? character;
  @JsonKey(name: 'profile_path')
  final String? profilePath;

  CastMember({
    required this.id,
    required this.name,
    this.character,
    this.profilePath,
  });

  String get fullProfilePath {
    if (profilePath == null || profilePath!.isEmpty) return '';
    return 'https://image.tmdb.org/t/p/w185$profilePath';
  }

  factory CastMember.fromJson(Map<String, dynamic> json) =>
      _$CastMemberFromJson(json);
  Map<String, dynamic> toJson() => _$CastMemberToJson(this);
}

@JsonSerializable()
class CrewMember {
  final int id;
  final String name;
  final String? job;

  CrewMember({
    required this.id,
    required this.name,
    this.job,
  });

  factory CrewMember.fromJson(Map<String, dynamic> json) =>
      _$CrewMemberFromJson(json);
  Map<String, dynamic> toJson() => _$CrewMemberToJson(this);
}


