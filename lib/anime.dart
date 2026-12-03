
import 'package:flutter/foundation.dart';

class Anime {
  final String id;
  final String name;
  final String desc;
  final String image;
  final String rating;
  final int? episodeCount;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    this.episodeCount,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    final attributes = _toStringMap(json['attributes']);

    final poster = _toStringMap(attributes['posterImage']);
    final cover = _toStringMap(attributes['coverImage']);

    final imageUrl = _firstValidString([
      poster['large'],
      poster['medium'],
      poster['small'],
      poster['original'],
      cover['large'],
      cover['original'],
      cover['small'],
    ]);

    final title = _firstValidString([
      attributes['canonicalTitle'],
      attributes['slug'],
    ]);

    final description = attributes['description'];
    final averageRating = attributes['averageRating'];
    final episodes = attributes['episodeCount'];

    // اطبع رابط الصورة في Terminal
    debugPrint('Anime image URL: $imageUrl');

    return Anime(
      id: json['id']?.toString() ?? '',
      name: title ?? 'Unknown title',
      desc: description is String &&
          description.trim().isNotEmpty
          ? description
          : 'No description',
      image: imageUrl ?? '',
      rating: averageRating is String &&
          averageRating.trim().isNotEmpty
          ? averageRating
          : 'N/A',
      episodeCount: episodes is num
          ? episodes.toInt()
          : null,
    );
  }

  static Map<String, dynamic> _toStringMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }

  static String? _firstValidString(List<dynamic> values) {
    for (final value in values) {
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}
