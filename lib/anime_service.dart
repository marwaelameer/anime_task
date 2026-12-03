import 'package:dio/dio.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_client.dart';
import 'package:myanime_1/api_exception.dart';

class AnimePage {
  final List<Anime> items;
  final String? next;
  final int? count;
  const AnimePage({required this.items, required this.next, this.count});
}

class AnimeService {
  AnimeService._();
  static final Dio _dio = ApiClient.instance.dio;
  static const _fields = 'canonicalTitle,description,averageRating,posterImage,episodeCount';

  static Future<AnimePage> getAnime({int offset = 0, String? search, String? status}) async {
    try {
      final params = <String, dynamic>{
        'page[limit]': 20,
        'page[offset]': offset,
        'fields[anime]': _fields,
      };
      if (search != null && search.trim().isNotEmpty) params['filter[text]'] = search.trim();
      if (status != null) params['filter[status]'] = status;
      final response = await _dio.get('/anime', queryParameters: params);
      final body = response.data;
      if (body is! Map || body['data'] is! List) {
        throw const ApiException('The server returned an unexpected response.');
      }
      final items = <Anime>[];
      for (final item in body['data'] as List) {
        try {
          if (item is Map<String, dynamic>) items.add(Anime.fromJson(item));
        } catch (_) {
          // A malformed record must not prevent the remaining records from rendering.
        }
      }
      final links = body['links'];
      final meta = body['meta'];
      return AnimePage(
        items: items,
        next: links is Map && links['next'] is String ? links['next'] as String : null,
        count: meta is Map && meta['count'] is num ? (meta['count'] as num).toInt() : null,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  static Future<List<Anime>> getFavourites(List<String> ids) async {
    if (ids.isEmpty) return [];
    try {
      final response = await _dio.get('/anime', queryParameters: {
        'filter[id]': ids.join(','),
        'page[limit]': 20,
        'fields[anime]': _fields,
      });
      final data = response.data['data'] as List;
      return data.whereType<Map<String, dynamic>>().map(Anime.fromJson).toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (_) {
      throw const ApiException('Failed to read data from the server.');
    }
  }
}
