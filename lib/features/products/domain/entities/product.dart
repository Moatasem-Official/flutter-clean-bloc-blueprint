import 'package:equatable/equatable.dart';

/// Pure domain entity representing a catalog product.
class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.rating,
    required this.ratingCount,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double rating;
  final int ratingCount;

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    description,
    category,
    price,
    rating,
    ratingCount,
  ];
}
