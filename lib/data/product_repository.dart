import '../models/product.dart';
import 'api_service.dart';
import 'favorites_storage.dart';

/// Coordinates remote product API requests and local favorites persistence.
class ProductRepository {
  final ApiService _apiService;
  final FavoritesStorage _favoritesStorage;

  /// Creates a [ProductRepository] with [apiService] and [favoritesStorage].
  ProductRepository({
    ApiService? apiService,
    FavoritesStorage? favoritesStorage,
  })  : _apiService = apiService ?? ApiService(),
        _favoritesStorage = favoritesStorage ?? FavoritesStorage();

  /// Fetches all products from the remote API.
  Future<List<Product>> getProducts() => _apiService.fetchProducts();

  /// Fetches all product category names from the remote API.
  Future<List<String>> getCategories() => _apiService.fetchCategories();

  /// Loads the locally saved set of favorite product IDs.
  Future<Set<int>> getFavoriteIds() => _favoritesStorage.loadFavorites();

  /// Persists the updated set of favorite product IDs locally.
  Future<void> saveFavoriteIds(Set<int> favoriteIds) {
    return _favoritesStorage.saveFavorites(favoriteIds);
  }
}
