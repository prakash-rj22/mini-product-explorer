import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mini_product_explorer/data/api_service.dart';
import 'package:mini_product_explorer/data/favorites_storage.dart';
import 'package:mini_product_explorer/data/product_repository.dart';
import 'package:mini_product_explorer/models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Product.fromJson', () {
    test('parses integer and double numeric values safely', () {
      final product = Product.fromJson({
        'id': 1,
        'title': 'Backpack',
        'price': 100, // integer JSON value
        'description': 'Everyday carry',
        'category': "men's clothing",
        'image': 'https://example.com/bag.png',
        'rating': {
          'rate': 4, // integer JSON value
          'count': 120,
        },
      });

      expect(product.id, 1);
      expect(product.price, 100.0);
      expect(product.rating.rate, 4.0);
      expect(product.rating.count, 120);
    });
  });

  group('ApiService', () {
    test('fetches products and categories on 200 OK', () async {
      final client = MockClient((request) async {
        if (request.url.path == '/products') {
          return http.Response(
            jsonEncode([
              {
                'id': 1,
                'title': 'Shirt',
                'price': 25.5,
                'description': 'Cotton shirt',
                'category': "men's clothing",
                'image': 'https://example.com/shirt.png',
                'rating': {'rate': 4.5, 'count': 10},
              },
            ]),
            200,
          );
        }
        if (request.url.path == '/products/categories') {
          return http.Response(
            jsonEncode(['electronics', 'jewelery']),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final api = ApiService(client: client);
      final products = await api.fetchProducts();
      final categories = await api.fetchCategories();

      expect(products, hasLength(1));
      expect(products.first.price, 25.5);
      expect(categories, ['electronics', 'jewelery']);
    });

    test('throws ApiException on non-200 status code', () async {
      final client = MockClient((_) async => http.Response('Error', 500));
      final api = ApiService(client: client);

      expect(api.fetchProducts(), throwsA(isA<ApiException>()));
    });

    test('throws ApiException on network ClientException', () async {
      final client = MockClient(
        (_) async => throw http.ClientException('No connection'),
      );
      final api = ApiService(client: client);

      expect(api.fetchCategories(), throwsA(isA<ApiException>()));
    });

    test('throws ApiException on timeout', () async {
      final client = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return http.Response('[]', 200);
      });
      final api = ApiService(
        client: client,
        timeout: const Duration(milliseconds: 5),
      );

      expect(api.fetchProducts(), throwsA(isA<ApiException>()));
    });
  });

  group('FavoritesStorage & ProductRepository', () {
    test('loads and saves favorite IDs via ProductRepository', () async {
      SharedPreferences.setMockInitialValues({});
      final client = MockClient((request) async {
        if (request.url.path == '/products') {
          return http.Response(jsonEncode([]), 200);
        }
        return http.Response(jsonEncode(['electronics']), 200);
      });

      final repository = ProductRepository(
        apiService: ApiService(client: client),
        favoritesStorage: FavoritesStorage(),
      );

      expect(await repository.getFavoriteIds(), isEmpty);

      await repository.saveFavoriteIds({1, 3, 7});
      expect(await repository.getFavoriteIds(), {1, 3, 7});
      expect(await repository.getProducts(), isEmpty);
      expect(await repository.getCategories(), ['electronics']);
    });
  });
}
