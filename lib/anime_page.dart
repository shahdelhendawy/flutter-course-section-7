import 'package:myanime_1/anime.dart';

/// One page of results from the API.
class AnimePage {
  final List<Anime> items;
  final bool hasNext; // false when the response has no links.next
  final int? total; // meta.count

  const AnimePage({required this.items, required this.hasNext, this.total});
}
