class Anime {
  final String id;
  final String name; // canonicalTitle (the real title)
  final String desc;
  final String? image; // null when the anime has no poster
  final String rating; // averageRating comes as a String, "N/A" if missing
  final int? episodeCount; // a number, null if unknown

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    required this.episodeCount,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    // Every step checks the type first, so a missing or wrong value
    // never throws. It just falls back to a default.
    final attrs = data["attributes"] is Map
        ? Map<String, dynamic>.from(data["attributes"] as Map)
        : <String, dynamic>{};
    final poster = attrs["posterImage"] is Map
        ? attrs["posterImage"] as Map
        : null;

    return Anime(
      id: data["id"]?.toString() ?? "",
      name:
          _text(attrs["canonicalTitle"]) ??
          _text(attrs["slug"]) ??
          "Unknown title",
      desc: _text(attrs["description"]) ?? "No description",
      image: _text(poster?["medium"]) ?? _text(poster?["small"]),
      rating: _text(attrs["averageRating"]) ?? "N/A",
      episodeCount: _number(attrs["episodeCount"]),
    );
  }
}

/// Returns a clean String, or null if the value is missing, empty or not text.
String? _text(dynamic value) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  if (value is num) return value.toString();
  return null;
}

/// Returns an int, or null if the value is missing or not a number.
int? _number(dynamic value) {
  if (value is num) return value.toInt();
  return null;
}
