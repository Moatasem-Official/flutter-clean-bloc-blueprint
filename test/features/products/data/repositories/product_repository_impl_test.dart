import 'package:dartz/dartz.dart';
import 'package:flutter_clean_bloc_blueprint/core/error/exceptions.dart';
import 'package:flutter_clean_bloc_blueprint/core/error/failures.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/data/datasources/product_local_datasource.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/data/datasources/product_remote_datasource.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/data/models/product_model.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/data/repositories/product_repository_impl.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/domain/entities/product.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemoteDataSource extends Mock implements ProductRemoteDataSource {}

class MockLocalDataSource extends Mock implements ProductLocalDataSource {}

void main() {
  late MockRemoteDataSource remoteDataSource;
  late MockLocalDataSource localDataSource;
  late ProductRepositoryImpl repository;

  const List<ProductModel> models = <ProductModel>[
    ProductModel(
      id: 1,
      title: 'Mechanical Keyboard',
      description: 'Tactile switches',
      category: 'electronics',
      price: 129.99,
      rating: 4.7,
      ratingCount: 95,
    ),
    ProductModel(
      id: 2,
      title: 'Cotton Hoodie',
      description: 'Heavyweight fleece',
      category: 'apparel',
      price: 59.0,
      rating: 4.3,
      ratingCount: 40,
    ),
  ];

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    localDataSource = MockLocalDataSource();
    repository = ProductRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );
  });

  group('ProductRepositoryImpl.getProducts', () {
    test('returns cached products immediately when cache is warm', () async {
      when(
        () => localDataSource.getCachedProducts(),
      ).thenAnswer((_) async => models);

      final Either<Failure, List<Product>> result = await repository
          .getProducts();

      expect(result, const Right<Failure, List<Product>>(models));
      verify(() => localDataSource.getCachedProducts()).called(1);
      verifyNever(() => remoteDataSource.fetchProducts());
    });

    test('fetches remote and updates cache on cache miss', () async {
      when(
        () => localDataSource.getCachedProducts(),
      ).thenThrow(const CacheException(message: 'Empty cache'));
      when(
        () => remoteDataSource.fetchProducts(),
      ).thenAnswer((_) async => models);
      when(
        () => localDataSource.cacheProducts(models),
      ).thenAnswer((_) async {});

      final Either<Failure, List<Product>> result = await repository
          .getProducts();

      expect(result, const Right<Failure, List<Product>>(models));
      verify(() => remoteDataSource.fetchProducts()).called(1);
      verify(() => localDataSource.cacheProducts(models)).called(1);
    });

    test('falls back to cached data on forceRefresh network failure', () async {
      when(
        () => remoteDataSource.fetchProducts(),
      ).thenThrow(const NetworkException());
      when(
        () => localDataSource.getCachedProducts(),
      ).thenAnswer((_) async => models);

      final Either<Failure, List<Product>> result = await repository
          .getProducts(forceRefresh: true);

      expect(result, const Right<Failure, List<Product>>(models));
    });

    test(
      'returns ServerFailure when remote fails and cache is empty',
      () async {
        when(
          () => localDataSource.getCachedProducts(),
        ).thenThrow(const CacheException(message: 'Empty cache'));
        when(() => remoteDataSource.fetchProducts()).thenThrow(
          const ServerException(message: 'Gateway timeout', statusCode: 504),
        );

        final Either<Failure, List<Product>> result = await repository
            .getProducts();

        expect(
          result,
          const Left<Failure, List<Product>>(
            ServerFailure('Gateway timeout', statusCode: 504),
          ),
        );
      },
    );
  });

  group('ProductRepositoryImpl.searchProducts', () {
    test('filters products case-insensitively by title or category', () async {
      when(
        () => localDataSource.getCachedProducts(),
      ).thenAnswer((_) async => models);

      final Either<Failure, List<Product>> result = await repository
          .searchProducts('KEYBOARD');

      result.fold(
        (Failure failure) => fail('Expected Right, got $failure'),
        (List<Product> items) => expect(items, <Product>[models.first]),
      );
    });
  });
}
