import 'dart:async';

import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/app_drawer.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:myanime_1/favourites_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  final List<Anime> _animes = [];
  Set<String> _favIds = {}; // this page's own copy of the favourite IDs

  int _offset = 0;
  int _requestId = 0; // every request gets a number; old answers are ignored
  bool _isLoading = false; // true while a request is running
  bool _hasMore = true; // false when the last page was reached
  String _query = ""; // the text we are searching for ("" = no search)
  String? _error; // shown only when the FIRST page failed

  /// Loads the next page, or restarts from the first page if [refresh] is true.
  Future<void> _load({bool refresh = false}) async {
    if (!refresh && (_isLoading || !_hasMore)) return; // no double requests

    final myId = ++_requestId;
    final startOffset = refresh ? 0 : _offset;
    final query = _query;
    debugPrint("Request: offset=$startOffset query='$query'");

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final page = await AnimeService.getAllData(
        offset: startOffset,
        query: query,
      );

      // The user left the page, or a newer request started (new search).
      if (!mounted || myId != _requestId) return;
      setState(() {
        if (refresh) _animes.clear();
        _animes.addAll(page.items);
        // The offset moves only after SUCCESS, so a failure retries the same page.
        _offset = startOffset + AnimeService.pageSize;
        _hasMore = page.hasNext;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || myId != _requestId) return;
      setState(() {
        _isLoading = false;
        if (_animes.isEmpty) _error = e.message; // first page: message + Retry
      });
      if (_animes.isNotEmpty) {
        // Page 2 or later: SnackBar, scrolling again retries.
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _loadFavourites() async {
    final ids = await FavouritesService.load();
    if (!mounted) return;
    setState(() => _favIds = ids.toSet());
  }

  Future<void> _toggleFavourite(Anime anime) async {
    final ids = await FavouritesService.toggle(anime.id);
    if (!mounted) return;
    setState(() => _favIds = ids.toSet());
  }

  /// Called on every key press. Waits 400 ms after the last key, then searches.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(value));
    setState(() {}); // shows or hides the clear (x) button
  }

  void _search(String value) {
    final text = value.trim();
    if (text == _query) return; // nothing changed
    setState(() {
      _query = text;
      _animes.clear();
      _offset = 0;
      _hasMore = true;
      _error = null;
    });
    _load(refresh: true);
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    _search(""); // back to the full list
  }

  @override
  void initState() {
    super.initState();
    debugPrint("Home: initState");
    _load();
    _loadFavourites();
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      if (_scrollController.position.pixels + 200 >
          _scrollController.position.maxScrollExtent) {
        _load();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("MyAnime (${AuthService.currentUser})")),
      drawer: AppDrawer(onFavouritesClosed: _loadFavourites),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: "Search anime...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    // Nothing to show yet: loading, error with Retry, or no results.
    if (_animes.isEmpty) {
      if (_isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      final message =
          _error ??
          (_query.isNotEmpty ? 'No results for "$_query"' : "No anime found");
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            if (_error != null)
              ElevatedButton(onPressed: _load, child: const Text("Retry")),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _load(refresh: true),
            child: GridView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
              ),
              itemCount: _animes.length,
              itemBuilder: (context, index) {
                final anime = _animes[index];
                return AnimeCard(
                  anime: anime,
                  isFavourite: _favIds.contains(anime.id),
                  onFavouritePressed: () => _toggleFavourite(anime),
                );
              },
            ),
          ),
        ),
        // Small loading indicator at the bottom while the next page loads.
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(12),
            child: CircularProgressIndicator(),
          ),
      ],
    );
  }
}
