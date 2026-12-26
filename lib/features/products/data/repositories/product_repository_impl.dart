import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_datasource.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';

/// Repository coordinating remote API reads, cache hydration, and typed failures.
class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({
    required ProductRemoteDataSource remoteDataSource,
    required ProductLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      try {
        final List<ProductModel> cached = await _localDataSource
            .getCachedProducts();
        return Right<Failure, List<Product>>(cached);
      } on CacheException {
        // Fall through to remote fetch on cache miss.
      }
    }

    try {
      final List<ProductModel> remoteProducts = await _remoteDataSource
          .fetchProducts();
      await _localDataSource.cacheProducts(remoteProducts);
      return Right<Failure, List<Product>>(remoteProducts);
    } on NetworkException catch (error) {
      return _fallbackToCache(NetworkFailure(error.message));
    } on ServerException catch (error) {
      return _fallbackToCache(
        ServerFailure(error.message, statusCode: error.statusCode),
      );
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts(String query) async {
    final Either<Failure, List<Product>> result = await getProducts();
    final String lowerQuery = query.trim().toLowerCase();

    return result.map((List<Product> products) {
      return products
          .where((Product product) {
            return product.title.toLowerCase().contains(lowerQuery) ||
                product.category.toLowerCase().contains(lowerQuery);
          })
          .toList(growable: false);
    });
  }

  Future<Either<Failure, List<Product>>> _fallbackToCache(
    Failure primaryFailure,
  ) async {
    try {
      final List<ProductModel> cached = await _localDataSource
          .getCachedProducts();
      return Right<Failure, List<Product>>(cached);
    } on CacheException {
      return Left<Failure, List<Product>>(primaryFailure);
    }
  }
}
