import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Filters products by a normalized text query.
class SearchProductsUseCase
    implements UseCase<List<Product>, SearchProductsParams> {
  const SearchProductsUseCase(this._repository);

  final ProductRepository _repository;

  @override
  Future<Either<Failure, List<Product>>> call(SearchProductsParams params) {
    final String normalizedQuery = params.query.trim();
    if (normalizedQuery.isEmpty) {
      return _repository.getProducts();
    }
    return _repository.searchProducts(normalizedQuery);
  }
}

class SearchProductsParams extends Equatable {
  const SearchProductsParams({required this.query});

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}
