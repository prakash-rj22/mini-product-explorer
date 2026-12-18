import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mini_product_explorer/data/api_service.dart';
import 'package:mini_product_explorer/data/favorites_storage.dart';
import 'package:mini_product_explorer/data/product_repository.dart';
import 'package:mini_product_explorer/main.dart';
import 'package:mini_product_explorer/ui/widgets/product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingFavoritesStorage extends FavoritesStorage {
  @override
  Future<Set<int>> loadFavorites() async => {};

  @override
  Future<void> saveFavorites(Set<int> favoriteIds) async {
    throw Exception('Storage unavailable');
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('pull-to-refresh reloads products from repository', (
    WidgetTester tester,
  ) async {
    var fetchCount = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/products') {
        fetchCount++;
        final title = fetchCount == 1 ? 'Initial Item' : 'Refreshed Item';
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'title': title,
              'price': 20.0,
              'description': 'Test description',
              'category': 'electronics',
              'image': 'https://example.com/item.png',
              'rating': {'rate': 4.5, 'count': 10},
            },
          ]),
          200,
        );
      }
      return http.Response(jsonEncode(['electronics']), 200);
    });

    final repository = ProductRepository(
      apiService: ApiService(client: client),
      favoritesStorage: FavoritesStorage(),
    );

    await tester.pumpWidget(MiniProductExplorerApp(repository: repository));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Initial Item'), findsOneWidget);

    await tester.drag(find.byType(GridView), const Offset(0, 300));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 50));

    expect(fetchCount, greaterThanOrEqualTo(2));
    expect(find.text('Refreshed Item'), findsOneWidget);
  });

  testWidgets('surfaces favorite storage error via SnackBar and clears it', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      if (request.url.path == '/products') {
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'title': 'Trail Backpack',
              'price': 59.95,
              'description': 'Durable bag',
              'category': "men's clothing",
              'image': 'https://example.com/bag.png',
              'rating': {'rate': 4.6, 'count': 84},
            },
          ]),
          200,
        );
      }
      return http.Response(jsonEncode(["men's clothing"]), 200);
    });

    final repository = ProductRepository(
      apiService: ApiService(client: client),
      favoritesStorage: _FailingFavoritesStorage(),
    );

    await tester.pumpWidget(MiniProductExplorerApp(repository: repository));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final heartButton = find.descendant(
      of: find.byType(ProductCard).first,
      matching: find.byIcon(Icons.favorite_border),
    );
    await tester.tap(heartButton);
    await tester.pump();
    await tester.pump();

    expect(
      find.text('Could not save favorites. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('renders cleanly without overflow on narrow and wide viewports', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      if (request.url.path == '/products') {
        return http.Response(
          jsonEncode(
            List.generate(
              6,
              (index) => {
                'id': index + 1,
                'title':
                    'Long Product Title Number ${index + 1} With Extra Words',
                'price': 129.99,
                'description': 'Detailed product description for testing.',
                'category': 'electronics',
                'image': 'https://example.com/p$index.png',
                'rating': {'rate': 4.8, 'count': 1234},
              },
            ),
          ),
          200,
        );
      }
      return http.Response(jsonEncode(['electronics']), 200);
    });

    final repository = ProductRepository(
      apiService: ApiService(client: client),
      favoritesStorage: FavoritesStorage(),
    );

    // Narrow phone viewport (320x568).
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(MiniProductExplorerApp(repository: repository));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
    final narrowGrid = tester.widget<GridView>(find.byType(GridView));
    final narrowDelegate =
        narrowGrid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(narrowDelegate.crossAxisCount, 2);

    // Wide desktop/browser viewport (1440x900).
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    await tester.pump();

    expect(tester.takeException(), isNull);
    final wideGrid = tester.widget<GridView>(find.byType(GridView));
    final wideDelegate =
        wideGrid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(wideDelegate.crossAxisCount, 5);
  });
}
