import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

/// Saves the favourite anime IDs of the logged-in user.
/// Each user has their own list: `favourites_<username>`.
class FavouritesService {
  static String get _key => "favourites_${AuthService.currentUser}";

  static Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return List<String>.from(prefs.getStringList(_key) ?? []);
  }

  /// Adds the ID if it is missing, removes it if it is there.
  /// Returns the new list of IDs.
  static Future<List<String>> toggle(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = List<String>.from(prefs.getStringList(_key) ?? []);
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    await prefs.setStringList(_key, ids);
    return ids;
  }
}
