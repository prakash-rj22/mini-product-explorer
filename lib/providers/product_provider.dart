import 'package:flutter/foundation.dart';

import '../data/product_repository.dart';
import '../models/product.dart';

/// Holds catalog, filter, and favorites UI state for the product explorer.
class ProductProvider extends ChangeNotifier {
  /// Repository used to load catalog data and persist favorites.
  final ProductRepository repository;

  bool _isLoading = false;
  String? _errorMessage;
  List<Product> _products = const [];
  List<String> _categories = const [];
  Set<int> _favoriteIds = const {};
  String _searchQuery = '';
  String _selectedCategory = 'All';

  /// Creates a [ProductProvider] backed by [repository].
  ProductProvider({required this.repository});

  /// Whether initial catalog data is currently being loaded.
  bool get isLoading => _isLoading;

  /// Latest user-facing error message, or `null` when there is no error.
  String? get errorMessage => _errorMessage;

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

  /// Products matching both [selectedCategory] and case-insensitive [searchQuery].
  List<Product> get filteredProducts {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    return _products.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      if (!matchesCategory) return false;

      if (normalizedQuery.isEmpty) return true;
      return product.title.toLowerCase().contains(normalizedQuery);
    }).toList();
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

  /// Resets both search query and category filter back to their defaults.
  void clearFilters() {
    if (_searchQuery.isEmpty && _selectedCategory == 'All') return;
    _searchQuery = '';
    _selectedCategory = 'All';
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
}
