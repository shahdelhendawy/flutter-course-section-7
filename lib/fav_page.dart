import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/app_drawer.dart';
import 'package:myanime_1/favourites_service.dart';
import 'package:go_router/go_router.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  List<Anime> _animes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    debugPrint("Fav: initState");
    _load();
  }

  /// Reads the saved IDs, then loads ALL of them in one request.
  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final ids = await FavouritesService.load();
      final animes = await AnimeService.getByIds(ids);
      if (!mounted) return;
      setState(() {
        _animes = animes;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _remove(Anime anime) async {
    await FavouritesService.toggle(anime.id);
    if (!mounted) return;
    // The card disappears right away, no reload needed.
    setState(() => _animes.removeWhere((a) => a.id == anime.id));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favourites"),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: "pop (temporary for Test 2)",
            onPressed: () => context.pop(),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _load, child: const Text("Retry")),
          ],
        ),
      );
    }
    if (_animes.isEmpty) {
      return const Center(child: Text("No favourites yet"));
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
      ),
      itemCount: _animes.length,
      itemBuilder: (context, index) {
        final anime = _animes[index];
        return AnimeCard(
          anime: anime,
          isFavourite: true, // everything on this page is a favourite
          onFavouritePressed: () => _remove(anime),
        );
      },
    );
  }
}
