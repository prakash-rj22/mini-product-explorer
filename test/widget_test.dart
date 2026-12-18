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
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ProductRepository buildFakeRepository({
    List<Map<String, dynamic>>? products,
    List<String>? categories,
    bool fail = false,
  }) {
    final sampleProducts = products ??
        [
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
    final sampleCategories =
        categories ?? ["men's clothing", 'electronics'];

    final client = MockClient((request) async {
      if (fail) {
        return http.Response('Server Error', 500);
      }
      if (request.url.path == '/products') {
        return http.Response(jsonEncode(sampleProducts), 200);
      }
      if (request.url.path == '/products/categories') {
        return http.Response(jsonEncode(sampleCategories), 200);
      }
      return http.Response('Not found', 404);
    });

    return ProductRepository(
      apiService: ApiService(client: client),
      favoritesStorage: FavoritesStorage(),
    );
  }

  test('ProductProvider combines category and case-insensitive search', () async {
    final provider = ProductProvider(repository: buildFakeRepository());
    await provider.loadInitialData();

    expect(provider.searchQuery, '');
    expect(provider.selectedCategory, 'All');
    expect(provider.filteredProducts, hasLength(2));

    provider.setSelectedCategory('electronics');
    expect(provider.filteredProducts.map((p) => p.title), ['USB-C Hub']);

    provider.setSearchQuery('usb');
    expect(provider.filteredProducts.map((p) => p.title), ['USB-C Hub']);

    provider.setSearchQuery('backpack');
    expect(provider.filteredProducts, isEmpty);
    expect(provider.products, hasLength(2));

    provider.clearFilters();
    expect(provider.searchQuery, '');
    expect(provider.selectedCategory, 'All');
    expect(provider.filteredProducts, hasLength(2));
  });

  testWidgets('loads and displays product cards and category filter bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MiniProductExplorerApp(repository: buildFakeRepository()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Mini Product Explorer'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text("Men's Clothing"), findsOneWidget);
    expect(find.text('Electronics'), findsOneWidget);
    expect(find.text('Trail Backpack'), findsOneWidget);
    expect(find.text('\$59.95'), findsOneWidget);
    expect(find.text('4.6 (84)'), findsOneWidget);
  });

  testWidgets('filters by category and search, and clears filters from empty view', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MiniProductExplorerApp(repository: buildFakeRepository()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('Electronics'));
    await tester.pump();

    expect(find.text('USB-C Hub'), findsOneWidget);
    expect(find.text('Trail Backpack'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nonexistent');
    await tester.pump();

    expect(find.byIcon(Icons.clear), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pump();

    expect(find.text('Trail Backpack'), findsOneWidget);
    expect(find.text('USB-C Hub'), findsOneWidget);
  });

  testWidgets('navigates to ProductDetailScreen when tapping a ProductCard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MiniProductExplorerApp(repository: buildFakeRepository()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('Trail Backpack'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final detailFinder = find.byType(ProductDetailScreen);
    expect(detailFinder, findsOneWidget);
    expect(find.text('Product Details'), findsOneWidget);
    expect(
      find.descendant(
        of: detailFinder,
        matching: find.text('Durable outdoor bag with padded laptop sleeve.'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: detailFinder,
        matching: find.text("Men's Clothing"),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: detailFinder, matching: find.text('\$59.95')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: detailFinder,
        matching: find.text('4.6 (84 reviews)'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows empty view when no products are returned', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MiniProductExplorerApp(
        repository: buildFakeRepository(products: [], categories: []),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('No products available.'), findsOneWidget);
  });

  testWidgets('shows error view and recovers when Retry is tapped', (
    WidgetTester tester,
  ) async {
    var shouldFail = true;
    final client = MockClient((request) async {
      if (shouldFail) {
        return http.Response('Server Error', 500);
      }
      if (request.url.path == '/products') {
        return http.Response(
          jsonEncode([
            {
              'id': 2,
              'title': 'Canvas Jacket',
              'price': 80,
              'description': 'Warm jacket',
              'category': "men's clothing",
              'image': 'https://example.com/jacket.png',
              'rating': {'rate': 4, 'count': 12},
            },
          ]),
          200,
        );
      }
      return http.Response(jsonEncode(["men's clothing"]), 200);
    });

    final repository = ProductRepository(
      apiService: ApiService(client: client),
      favoritesStorage: FavoritesStorage(),
    );

    await tester.pumpWidget(MiniProductExplorerApp(repository: repository));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Canvas Jacket'), findsOneWidget);
    expect(find.text('\$80.00'), findsOneWidget);
    expect(find.text('4.0 (12)'), findsOneWidget);
  });
}
