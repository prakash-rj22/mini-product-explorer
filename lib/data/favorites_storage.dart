import 'package:shared_preferences/shared_preferences.dart';

/// Persists favorite product IDs locally using [SharedPreferences].
class FavoritesStorage {
  static const String _favoritesKey = 'favorite_product_ids';

  /// Loads the saved set of favorite product IDs from local storage.
  Future<Set<int>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final storedIds = prefs.getStringList(_favoritesKey) ?? const <String>[];

    return storedIds
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
  }

  /// Saves the given [favoriteIds] set to local storage.
  Future<void> saveFavorites(Set<int> favoriteIds) async {
    final prefs = await SharedPreferences.getInstance();
    final serializedIds = favoriteIds.map((id) => id.toString()).toList();
    await prefs.setStringList(_favoritesKey, serializedIds);
  }
}
