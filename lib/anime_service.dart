import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_page.dart';
import 'package:myanime_1/api_client.dart';
import 'package:myanime_1/api_exception.dart';

class AnimeService {
  static const pageSize = 20; // the maximum Kitsu allows

  // Only the fields the screen shows (the server sends less data).
  static const _fields =
      "canonicalTitle,description,averageRating,posterImage,episodeCount";

  /// Turns the "data" list of a response into Anime objects.
  /// One broken anime must never break the whole page.
  static List<Anime> _parseItems(dynamic data) {
    final List<Anime> items = [];
    if (data is! List) return items;
    for (var item in data) {
      try {
        items.add(Anime.fromJson(item));
      } catch (_) {
        // skip this one item
      }
    }
    return items;
  }

  /// [query] is the search text. Empty means "no search, show everything".
  static Future<AnimePage> getAllData({
    int offset = 0,
    String query = "",
  }) async {
    try {
      final response = await ApiClient.dio.get(
        "/anime",
        queryParameters: {
          "page[limit]": pageSize,
          "page[offset]": offset,
          "fields[anime]": _fields,

          if (query.isNotEmpty) "filter[text]": query,
        },
      );
      final body = response.data;
      final items = _parseItems(body["data"]);

      // No links.next means this was the last page.
      final links = body["links"];
      final hasNext = links is Map && links["next"] != null;

      final meta = body["meta"];
      final total = meta is Map && meta["count"] is num
          ? (meta["count"] as num).toInt()
          : null;

      return AnimePage(items: items, hasNext: hasNext, total: total);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException("Failed to read data from the server.");
    }
  }

  /// Loads many anime in ONE request: GET /anime?filter[id]=1,5,11
  /// (Kitsu allows 20 per request, so more than 20 IDs are split in groups.)
  static Future<List<Anime>> getByIds(List<String> ids) async {
    if (ids.isEmpty) return []; // nothing to ask for, no request at all
    try {
      final List<Anime> result = [];
      for (var i = 0; i < ids.length; i += pageSize) {
        final group = ids.sublist(i, min(i + pageSize, ids.length));
        debugPrint("Request: filter[id]=${group.join(",")}");
        final response = await ApiClient.dio.get(
          "/anime",
          queryParameters: {
            "filter[id]": group.join(","),
            "page[limit]": pageSize,
            "fields[anime]": _fields,
          },
        );
        result.addAll(_parseItems(response.data["data"]));
      }
      return result;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException("Failed to read data from the server.");
    }
  }
}
