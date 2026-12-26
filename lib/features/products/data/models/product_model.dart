import '../../domain/entities/product.dart';

/// Data-transfer model with safe JSON serialization and domain mapping.
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.price,
    required super.rating,
    required super.ratingCount,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> ratingMap =
        json['rating'] is Map<String, dynamic>
        ? json['rating'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'general',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rating: (ratingMap['rate'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (ratingMap['count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'rating': <String, dynamic>{'rate': rating, 'count': ratingCount},
    };
  }
}
