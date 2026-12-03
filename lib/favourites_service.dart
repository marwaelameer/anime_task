import 'package:shared_preferences/shared_preferences.dart';

class FavouritesService {
  static String _key(String username) => 'favourites_$username';

  Future<List<String>> getIds(String username) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key(username)) ?? <String>[];
  }

  Future<bool> contains(String username, String id) async => (await getIds(username)).contains(id);

  Future<List<String>> toggle(String username, String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_key(username)) ?? <String>[];
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    await prefs.setStringList(_key(username), ids);
    return ids;
  }

  Future<void> remove(String username, String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_key(username)) ?? <String>[];
    ids.remove(id);
    await prefs.setStringList(_key(username), ids);
  }
}
