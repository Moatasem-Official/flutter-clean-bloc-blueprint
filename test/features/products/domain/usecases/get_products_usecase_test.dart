import 'package:dartz/dartz.dart';
import 'package:flutter_clean_bloc_blueprint/core/error/failures.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/domain/entities/product.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/domain/repositories/product_repository.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/domain/usecases/get_products_usecase.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/domain/usecases/search_products_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository repository;
  late GetProductsUseCase getProductsUseCase;
  late SearchProductsUseCase searchProductsUseCase;

  const List<Product> sampleProducts = <Product>[
    Product(
      id: 1,
      title: 'Noise-Canceling Headphones',
      description: 'Wireless studio headphones',
      category: 'electronics',
      price: 199.0,
      rating: 4.8,
      ratingCount: 310,
    ),
  ];

  setUp(() {
    repository = MockProductRepository();
    getProductsUseCase = GetProductsUseCase(repository);
    searchProductsUseCase = SearchProductsUseCase(repository);
  });

  group('GetProductsUseCase', () {
    test('delegates forceRefresh parameter to ProductRepository', () async {
      when(() => repository.getProducts(forceRefresh: true)).thenAnswer(
        (_) async => const Right<Failure, List<Product>>(sampleProducts),
      );

      final Either<Failure, List<Product>> result = await getProductsUseCase(
        const GetProductsParams(forceRefresh: true),
      );

      expect(result, const Right<Failure, List<Product>>(sampleProducts));
      verify(() => repository.getProducts(forceRefresh: true)).called(1);
      verifyNoMoreInteractions(repository);
    });
  });

  group('SearchProductsUseCase', () {
    test('fetches full catalog when query is whitespace only', () async {
      when(() => repository.getProducts(forceRefresh: false)).thenAnswer(
        (_) async => const Right<Failure, List<Product>>(sampleProducts),
      );

      final Either<Failure, List<Product>> result = await searchProductsUseCase(
        const SearchProductsParams(query: '   '),
      );

      expect(result, const Right<Failure, List<Product>>(sampleProducts));
      verify(() => repository.getProducts(forceRefresh: false)).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('trims non-empty query before querying repository', () async {
      when(() => repository.searchProducts('headphones')).thenAnswer(
        (_) async => const Right<Failure, List<Product>>(sampleProducts),
      );

      final Either<Failure, List<Product>> result = await searchProductsUseCase(
        const SearchProductsParams(query: '  headphones  '),
      );

      expect(result, const Right<Failure, List<Product>>(sampleProducts));
      verify(() => repository.searchProducts('headphones')).called(1);
      verifyNoMoreInteractions(repository);
    });
  });
}
