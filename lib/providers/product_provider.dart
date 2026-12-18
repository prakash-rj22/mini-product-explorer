import 'package:flutter/foundation.dart';

import '../data/product_repository.dart';
import '../models/product.dart';

/// Holds catalog, filter, and favorites UI state for the product explorer.
class ProductProvider extends ChangeNotifier {
  /// Repository used to load catalog data and persist favorites.
  final ProductRepository repository;

  bool _isLoading = false;
  String? _errorMessage;
  String? _favoriteErrorMessage;
  List<Product> _products = const [];
  List<String> _categories = const [];
  Set<int> _favoriteIds = const {};
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _showFavoritesOnly = false;

  /// Creates a [ProductProvider] backed by [repository].
  ProductProvider({required this.repository});

  /// Whether initial catalog data is currently being loaded.
  bool get isLoading => _isLoading;

  /// Latest catalog loading error message, or `null` when there is no error.
  String? get errorMessage => _errorMessage;

  /// Latest favorites persistence error message, or `null` when none occurred.
  String? get favoriteErrorMessage => _favoriteErrorMessage;

  /// All loaded products in their original order.
  List<Product> get products => List.unmodifiable(_products);

  /// All loaded product categories.
  List<String> get categories => List.unmodifiable(_categories);

  /// Locally saved favorite product IDs.
  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);

  /// Current search text entered by the user.
  String get searchQuery => _searchQuery;

  /// Currently selected category filter (`'All'` shows every category).
  String get selectedCategory => _selectedCategory;

  /// Whether only favorited products should be shown.
  bool get showFavoritesOnly => _showFavoritesOnly;

  /// Returns `true` when [productId] is marked as a favorite.
  bool isFavorite(int productId) => _favoriteIds.contains(productId);

  /// Products matching favorites filter, [selectedCategory], and [searchQuery].
  List<Product> get filteredProducts {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    return _products.where((product) {
      if (_showFavoritesOnly && !_favoriteIds.contains(product.id)) {
        return false;
      }

      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      if (!matchesCategory) return false;

      if (normalizedQuery.isEmpty) return true;
      return product.title.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  /// Clears the pending [favoriteErrorMessage] after it has been surfaced.
  void clearFavoriteError() {
    _favoriteErrorMessage = null;
  }

  /// Toggles favorite status for [productId] and persists the updated set.
  ///
  /// Updates in-memory state immediately for responsive UI and rolls back if
  /// persisting to local storage fails.
  Future<void> toggleFavorite(int productId) async {
    final previousFavorites = Set<int>.from(_favoriteIds);
    final updatedFavorites = Set<int>.from(_favoriteIds);

    if (!updatedFavorites.add(productId)) {
      updatedFavorites.remove(productId);
    }

    _favoriteIds = updatedFavorites;
    _favoriteErrorMessage = null;
    notifyListeners();

    try {
      await repository.saveFavoriteIds(updatedFavorites);
    } catch (_) {
      _favoriteIds = previousFavorites;
      _favoriteErrorMessage = 'Could not save favorites. Please try again.';
      notifyListeners();
    }
  }

  /// Updates [searchQuery] and notifies listeners when it changes.
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  /// Updates [selectedCategory] and notifies listeners when it changes.
  void setSelectedCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  /// Toggles whether only favorite products are displayed.
  void toggleShowFavoritesOnly() {
    _showFavoritesOnly = !_showFavoritesOnly;
    notifyListeners();
  }

  /// Resets search query, category filter, and favorites-only filter.
  void clearFilters() {
    if (_searchQuery.isEmpty &&
        _selectedCategory == 'All' &&
        !_showFavoritesOnly) {
      return;
    }
    _searchQuery = '';
    _selectedCategory = 'All';
    _showFavoritesOnly = false;
    notifyListeners();
  }

  /// Loads products, categories, and saved favorite IDs from [ProductRepository].
  Future<void> loadInitialData() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>([
        repository.getProducts(),
        repository.getCategories(),
        repository.getFavoriteIds(),
      ]);

      _products = results[0] as List<Product>;
      _categories = results[1] as List<String>;
      _favoriteIds = results[2] as Set<int>;
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Retries loading the initial catalog and favorites data.
  Future<void> retry() => loadInitialData();

  /// Refreshes catalog and favorites data (used by pull-to-refresh).
  Future<void> refresh() => loadInitialData();
}
