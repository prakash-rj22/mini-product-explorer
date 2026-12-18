import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mini_product_explorer/data/api_service.dart';
import 'package:mini_product_explorer/data/favorites_storage.dart';
import 'package:mini_product_explorer/data/product_repository.dart';
import 'package:mini_product_explorer/main.dart';
import 'package:mini_product_explorer/providers/product_provider.dart';
import 'package:mini_product_explorer/ui/screens/product_detail_screen.dart';
import 'package:mini_product_explorer/ui/widgets/product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingFavoritesStorage extends FavoritesStorage {
  @override
  Future<Set<int>> loadFavorites() async => {1};

  @override
  Future<void> saveFavorites(Set<int> favoriteIds) async {
    throw Exception('Disk write failed');
  }
}

ProductRepository _buildRepository({FavoritesStorage? favoritesStorage}) {
  final products = [
    {
      'id': 1,
      'title': 'Trail Backpack',
      'price': 59.95,
      'description': 'Durable outdoor bag with padded laptop sleeve.',
      'category': "men's clothing",
      'image': 'https://example.com/bag.png',
      'rating': {'rate': 4.6, 'count': 84},
    },
    {
      'id': 2,
      'title': 'USB-C Hub',
      'price': 39.5,
      'description': 'Multi-port aluminum adapter for laptops.',
      'category': 'electronics',
      'image': 'https://example.com/hub.png',
      'rating': {'rate': 4.2, 'count': 41},
    },
  ];

  final client = MockClient((request) async {
    if (request.url.path == '/products') {
      return http.Response(jsonEncode(products), 200);
    }
    if (request.url.path == '/products/categories') {
      return http.Response(
        jsonEncode(["men's clothing", 'electronics']),
        200,
      );
    }
    return http.Response('Not found', 404);
  });

  return ProductRepository(
    apiService: ApiService(client: client),
    favoritesStorage: favoritesStorage ?? FavoritesStorage(),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ProductProvider favorites unit tests', () {
    test('toggles favorites and persists across provider reloads', () async {
      final firstProvider = ProductProvider(repository: _buildRepository());
      await firstProvider.loadInitialData();

      expect(firstProvider.isFavorite(1), isFalse);

      await firstProvider.toggleFavorite(1);
      expect(firstProvider.isFavorite(1), isTrue);
      expect(firstProvider.favoriteIds, {1});

      // Simulate restarting the app with a fresh repository and provider.
      final reloadedProvider = ProductProvider(repository: _buildRepository());
      await reloadedProvider.loadInitialData();

      expect(reloadedProvider.isFavorite(1), isTrue);
      expect(reloadedProvider.favoriteIds, {1});
    });

    test('rolls back favorite state and sets error when persistence fails', () async {
      final provider = ProductProvider(
        repository: _buildRepository(
          favoritesStorage: _FailingFavoritesStorage(),
        ),
      );
      await provider.loadInitialData();

      expect(provider.isFavorite(1), isTrue);
      expect(provider.isFavorite(2), isFalse);

      await provider.toggleFavorite(2);

      expect(provider.isFavorite(2), isFalse);
      expect(provider.favoriteIds, {1});
      expect(provider.favoriteErrorMessage, isNotNull);
    });

    test('combines showFavoritesOnly with category/search and clearFilters', () async {
      final provider = ProductProvider(repository: _buildRepository());
      await provider.loadInitialData();
      await provider.toggleFavorite(1);
      await provider.toggleFavorite(2);

      provider.toggleShowFavoritesOnly();
      expect(provider.showFavoritesOnly, isTrue);
      expect(provider.filteredProducts.map((p) => p.id), [1, 2]);

      provider.setSelectedCategory('electronics');
      expect(provider.filteredProducts.map((p) => p.id), [2]);

      provider.setSearchQuery('hub');
      expect(provider.filteredProducts.map((p) => p.id), [2]);

      provider.clearFilters();
      expect(provider.showFavoritesOnly, isFalse);
      expect(provider.selectedCategory, 'All');
      expect(provider.searchQuery, '');
      expect(provider.filteredProducts, hasLength(2));
    });
  });

  group('Milestone 5 favorites widget tests', () {
    testWidgets('tapping heart on ProductCard toggles without navigating', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MiniProductExplorerApp(repository: _buildRepository()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final firstCard = find.byType(ProductCard).first;
      final firstCardHeart = find.descendant(
        of: firstCard,
        matching: find.byIcon(Icons.favorite_border),
      );

      await tester.tap(firstCardHeart);
      await tester.pump();

      expect(find.byType(ProductDetailScreen), findsNothing);
      expect(
        find.descendant(
          of: firstCard,
          matching: find.byIcon(Icons.favorite),
        ),
        findsOneWidget,
      );
    });

    testWidgets('synchronizes favorites between List and Detail screens', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MiniProductExplorerApp(repository: _buildRepository()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Navigate to detail screen for Trail Backpack (not yet favorited).
      await tester.tap(find.text('Trail Backpack'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final detailAppBar = find.descendant(
        of: find.byType(ProductDetailScreen),
        matching: find.byType(AppBar),
      );
      final detailHeart = find.descendant(
        of: detailAppBar,
        matching: find.byIcon(Icons.favorite_border),
      );
      expect(detailHeart, findsOneWidget);

      // Toggle favorite on Detail screen.
      await tester.tap(detailHeart);
      await tester.pump();

      expect(
        find.descendant(
          of: detailAppBar,
          matching: find.byIcon(Icons.favorite),
        ),
        findsOneWidget,
      );

      // Pop back to List screen and verify the card reflects the favorite state.
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final firstCard = find.byType(ProductCard).first;
      expect(
        find.descendant(
          of: firstCard,
          matching: find.byIcon(Icons.favorite),
        ),
        findsOneWidget,
      );
    });

    testWidgets('AppBar favorites filter shows saved items and empty state', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MiniProductExplorerApp(repository: _buildRepository()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Toggle favorites-only before any favorites exist -> empty state.
      await tester.tap(find.byTooltip('Show favorites only'));
      await tester.pump();

      expect(
        find.text(
          'No favorite products yet. Tap the heart icon on any product to save it.',
        ),
        findsOneWidget,
      );
      expect(find.text('Show all products'), findsOneWidget);

      // Clear filters from empty state, favorite the second card, then filter.
      await tester.tap(find.text('Show all products'));
      await tester.pump();

      final secondCard = find.byType(ProductCard).at(1);
      await tester.tap(
        find.descendant(
          of: secondCard,
          matching: find.byIcon(Icons.favorite_border),
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Show favorites only'));
      await tester.pump();

      expect(find.text('USB-C Hub'), findsOneWidget);
      expect(find.text('Trail Backpack'), findsNothing);
    });
  });
}
