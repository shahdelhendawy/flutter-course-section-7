import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';

class AnimeCard extends StatelessWidget {
  final Anime anime;
  final bool isFavourite; // filled heart when true
  final VoidCallback onFavouritePressed;

  const AnimeCard({
    super.key,
    required this.anime,
    required this.isFavourite,
    required this.onFavouritePressed,
  });

  // Shown when the anime has no image, or the image fails to load.
  Widget _placeholder(double width, double height) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade300,
      child: const Icon(Icons.image_not_supported, size: 40),
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    return Container(
      width: height / 4,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).colorScheme.onPrimary,
        border: Border.all(color: Theme.of(context).colorScheme.primary),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              anime.image == null
                  ? _placeholder(width / 4, height / 4)
                  : Image.network(
                      anime.image!,
                      fit: BoxFit.fill,
                      width: width / 4,
                      height: height / 4,
                      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                      errorBuilder: (context, object, trace) {
                        return _placeholder(width / 4, height / 4);
                      },
                    ),
              Positioned(
                top: 10,
                left: 10,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(3),
                  ),
                  onPressed: onFavouritePressed,
                  icon: Icon(
                    isFavourite ? Icons.favorite : Icons.favorite_border,
                    color: Colors.red,
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.red),
                    color: Colors.red,
                  ),
                  child: Text(
                    anime.rating,
                    style: const TextStyle(color: Colors.black, fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
          Text(anime.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text("Episodes: ${anime.episodeCount ?? "N/A"}"),
          Text(anime.desc, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
