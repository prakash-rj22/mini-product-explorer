import 'package:flutter/foundation.dart';

import '../data/product_repository.dart';
import '../models/product.dart';

/// Holds catalog and favorites UI state for the product explorer screens.
class ProductProvider extends ChangeNotifier {
  /// Repository used to load catalog data and persist favorites.
  final ProductRepository repository;

  bool _isLoading = false;
  String? _errorMessage;
  List<Product> _products = const [];
  List<String> _categories = const [];
  Set<int> _favoriteIds = const {};

  /// Creates a [ProductProvider] backed by [repository].
  ProductProvider({required this.repository});

  /// Whether initial catalog data is currently being loaded.
  bool get isLoading => _isLoading;

  /// Latest user-facing error message, or `null` when there is no error.
  String? get errorMessage => _errorMessage;

  /// All loaded products.
  List<Product> get products => List.unmodifiable(_products);

  /// All loaded product categories.
  List<String> get categories => List.unmodifiable(_categories);

  /// Locally saved favorite product IDs.
  Set<int> get favoriteIds => Set.unmodifiable(_favoriteIds);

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
