import 'package:flutter_test/flutter_test.dart';
import 'package:myanime_1/anime.dart';

void main() {
  test('Anime.fromJson survives null fields', () {
    final anime = Anime.fromJson({
      "id": "99",
      "attributes": {
        "canonicalTitle": "Test Anime",
        "description": null,
        "averageRating": null,
        "posterImage": null,
        "episodeCount": null,
      },
    });

    expect(anime.name, "Test Anime");
    expect(anime.desc, "No description");
    expect(anime.rating, "N/A");
    expect(anime.image, isNull);
    expect(anime.episodeCount, isNull);
  });

  test('Anime.fromJson survives an item with no attributes at all', () {
    final anime = Anime.fromJson({"id": "1"});

    expect(anime.name, "Unknown title");
    expect(anime.rating, "N/A");
  });
}
