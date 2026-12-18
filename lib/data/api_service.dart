import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Exception thrown when an API request fails or returns invalid data.
class ApiException implements Exception {
  /// Human-readable description of the failure.
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Fetches product catalog data from the FakeStore REST API.
class ApiService {
  static const String _baseUrl = 'https://fakestoreapi.com';
  static const Duration _defaultTimeout = Duration(seconds: 15);

  final http.Client _client;

  /// Maximum time to wait for each HTTP request before failing.
  final Duration timeout;

  /// Creates an [ApiService] with an optional [http.Client] and [timeout].
  ApiService({
    http.Client? client,
    this.timeout = _defaultTimeout,
  }) : _client = client ?? http.Client();

  /// Fetches the full list of products from FakeStore.
  Future<List<Product>> fetchProducts() async {
    final decoded = await _getJson('/products');
    if (decoded is! List) {
      throw const ApiException('Unexpected response format for products.');
    }

    return decoded
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Fetches the list of available product categories from FakeStore.
  Future<List<String>> fetchCategories() async {
    final decoded = await _getJson('/products/categories');
    if (decoded is! List) {
      throw const ApiException('Unexpected response format for categories.');
    }

    return decoded.map((item) => item.toString()).toList();
  }

  Future<dynamic> _getJson(String path) async {
    final uri = Uri.parse('$_baseUrl$path');

    try {
      final response = await _client.get(uri).timeout(timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Server returned status ${response.statusCode}. Please try again.',
        );
      }

      return jsonDecode(response.body);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Request timed out. Please check your connection and try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Network error. Please check your internet connection and try again.',
      );
    } on FormatException {
      throw const ApiException('Received invalid data from the server.');
    } catch (_) {
      throw const ApiException('Failed to load data. Please try again.');
    }
  }
}
