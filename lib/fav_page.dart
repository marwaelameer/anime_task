import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:myanime_1/favourites_service.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});
  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  final _favourites = FavouritesService();
  List<Anime> animes = [];
  Set<String> ids = {};
  bool loading = true;
  String? error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { loading = true; error = null; });
    try {
      final user = AuthService.instance.username;
      final saved = user == null ? <String>[] : await _favourites.getIds(user);
      final data = await AnimeService.getFavourites(saved);
      if (!mounted) return;
      setState(() { ids = saved.toSet(); animes = data; loading = false; });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() { error = e.message; loading = false; });
    }
  }

  Future<void> _remove(Anime anime) async {
    final user = AuthService.instance.username;
    if (user == null) return;
    await _favourites.remove(user, anime.id);
    if (!mounted) return;
    setState(() { ids.remove(anime.id); animes.removeWhere((item) => item.id == anime.id); });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Favourites')),
    drawer: Drawer(child: ListView(children: [
      const DrawerHeader(child: Text('MyAnime')),
      ListTile(leading: const Icon(Icons.home), title: const Text('Home'), onTap: () => context.go('/home')),
      ListTile(leading: const Icon(Icons.favorite), title: const Text('Favourites'), onTap: () => context.go('/fav')),
      ListTile(leading: const Icon(Icons.logout), title: const Text('Log out'), onTap: () async { await AuthService.instance.logout(); if (context.mounted) context.go('/login'); }),
    ])),
    body: loading ? const Center(child: CircularProgressIndicator())
        : error != null ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(error!), ElevatedButton(onPressed: _load, child: const Text('Retry'))]))
        : animes.isEmpty ? const Center(child: Text('No favourites yet'))
        : GridView.builder(padding: const EdgeInsets.all(8), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .58, crossAxisSpacing: 8, mainAxisSpacing: 8), itemCount: animes.length, itemBuilder: (context, index) {
          final anime = animes[index];
          return AnimeCard(anime: anime, isFavourite: ids.contains(anime.id), onFavourite: () => _remove(anime));
        }),
  );
}
