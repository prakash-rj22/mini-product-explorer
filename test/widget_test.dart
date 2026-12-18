import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mini_product_explorer/data/api_service.dart';
import 'package:mini_product_explorer/data/favorites_storage.dart';
import 'package:mini_product_explorer/data/product_repository.dart';
import 'package:mini_product_explorer/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('loads and displays product cards', (WidgetTester tester) async {
    final client = MockClient((request) async {
      if (request.url.path == '/products') {
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'title': 'Trail Backpack',
              'price': 59.95,
              'description': 'Durable outdoor bag',
              'category': 'bags',
              'image': 'https://example.com/bag.png',
              'rating': {'rate': 4.6, 'count': 84},
            },
          ]),
          200,
        );
      }
      return http.Response(jsonEncode(['bags']), 200);
    });

    final repository = ProductRepository(
      apiService: ApiService(client: client),
      favoritesStorage: FavoritesStorage(),
    );

    await tester.pumpWidget(MiniProductExplorerApp(repository: repository));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Mini Product Explorer'), findsOneWidget);
    expect(find.text('Trail Backpack'), findsOneWidget);
    expect(find.text('\$59.95'), findsOneWidget);
    expect(find.text('4.6 (84)'), findsOneWidget);
  });

  testWidgets('shows empty view when no products are returned', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response(jsonEncode([]), 200);
    });

    final repository = ProductRepository(
      apiService: ApiService(client: client),
      favoritesStorage: FavoritesStorage(),
    );

    await tester.pumpWidget(MiniProductExplorerApp(repository: repository));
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
