
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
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
  final _favourites = FavouritesService();

  final List<Anime> animes = [];

  Set<String> favouriteIds = {};

  int offset = 0;
  bool loading = false;
  bool hasMore = true;
  String? error;
  int? resultCount;

  @override
  void initState() {
    super.initState();

    debugPrint('Home: initState');

    _loadFavouriteIds();
    _loadPage(reset: true);

    _scrollController.addListener(_onScroll);
  }

  Future<void> _loadFavouriteIds() async {
    final user = AuthService.instance.username;

    if (user == null) return;

    final ids = await _favourites.getIds(user);

    if (!mounted) return;

    setState(() {
      favouriteIds = ids.toSet();
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients || loading || !hasMore) return;

    if (_scrollController.position.pixels + 250 >=
        _scrollController.position.maxScrollExtent) {
      _loadPage();
    }
  }

  Future<void> _loadPage({bool reset = false}) async {
    if (loading) return;

    if (reset) {
      offset = 0;
      hasMore = true;
      animes.clear();
      error = null;
    }

    if (!hasMore) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final query = _searchController.text.trim();

      final page = await AnimeService.getAnime(
        offset: offset,
        search: query.isEmpty ? null : query,
        status: query.isEmpty ? 'upcoming' : null,
      );

      if (!mounted) return;

      setState(() {
        animes.addAll(page.items);
        offset += page.items.length;
        hasMore = page.next != null && page.items.isNotEmpty;
        resultCount = page.count;
        loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = e.message;
      });

      if (!reset && animes.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _toggleFavourite(Anime anime) async {
    final user = AuthService.instance.username;

    if (user == null) return;

    final ids = await _favourites.toggle(user, anime.id);

    if (!mounted) return;

    setState(() {
      favouriteIds = ids.toSet();
    });
  }

  Future<void> _search(String value) async {
    _loadPage(reset: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyAnime'),
        actions: [
          IconButton(
            tooltip: 'Favourites',
            onPressed: () async {
              await context.push('/fav');

              if (!mounted) return;

              await _loadFavouriteIds();
            },
            icon: const Icon(Icons.favorite),
          ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              child: Text(
                'MyAnime\n${AuthService.instance.username ?? ''}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),

            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => context.go('/home'),
            ),

            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favourites'),
              onTap: () => context.go('/fav'),
            ),

            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: () async {
                await AuthService.instance.logout();

                if (context.mounted) {
                  context.go('/login');
                }
              },
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onSubmitted: _search,
              onChanged: (value) {
                if (value.isEmpty) {
                  _loadPage(reset: true);
                }
              },
              decoration: InputDecoration(
                labelText: 'Search anime',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _loadPage(reset: true);
                  },
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),

          Expanded(
            child: animes.isEmpty && loading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : animes.isEmpty && error != null
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => _loadPage(reset: true),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
                : animes.isEmpty
                ? Center(
              child: Text(
                _searchController.text.isNotEmpty &&
                    resultCount == 0
                    ? 'No results for "${_searchController.text}"'
                    : 'No anime found',
              ),
            )
                : RefreshIndicator(
              onRefresh: () => _loadPage(reset: true),
              child: GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(8),

                // عرض 5 كروت في كل صف
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  childAspectRatio: .58,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),

                itemCount:
                animes.length + (loading ? 1 : 0),

                itemBuilder: (context, index) {
                  if (index == animes.length) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final anime = animes[index];

                  return AnimeCard(
                    anime: anime,
                    isFavourite:
                    favouriteIds.contains(anime.id),
                    onFavourite: () =>
                        _toggleFavourite(anime),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
