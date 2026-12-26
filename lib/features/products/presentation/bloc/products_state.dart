import 'package:equatable/equatable.dart';

import '../../domain/entities/product.dart';

enum ProductsStatus { initial, loading, loaded, empty, failure }

class ProductsState extends Equatable {
  const ProductsState({
    this.status = ProductsStatus.initial,
    this.products = const <Product>[],
    this.searchQuery = '',
    this.errorMessage,
  });

  final ProductsStatus status;
  final List<Product> products;
  final String searchQuery;
  final String? errorMessage;

  ProductsState copyWith({
    ProductsStatus? status,
    List<Product>? products,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    products,
    searchQuery,
    errorMessage,
  ];
}
