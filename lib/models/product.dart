/// Rating details for a product returned by the FakeStore API.
class Rating {
  /// Average customer rating score.
  final double rate;

  /// Total number of customer ratings.
  final int count;

  const Rating({
    required this.rate,
    required this.count,
  });

  /// Creates a [Rating] from a decoded JSON map.
  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      rate: (json['rate'] as num).toDouble(),
      count: (json['count'] as num).toInt(),
    );
  }
}

/// Product item returned by the FakeStore API.
class Product {
  /// Unique product identifier.
  final int id;

  /// Display title of the product.
  final String title;

  /// Unit price in USD.
  final double price;

  /// Detailed product description.
  final String description;

  /// Category name the product belongs to.
  final String category;

  /// URL of the product image.
  final String image;

  /// Rating summary for the product.
  final Rating rating;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
  });

  /// Creates a [Product] from a decoded JSON map.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String,
      category: json['category'] as String,
      image: json['image'] as String,
      rating: Rating.fromJson(json['rating'] as Map<String, dynamic>),
    );
  }
}
