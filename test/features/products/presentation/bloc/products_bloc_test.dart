import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_clean_bloc_blueprint/core/error/failures.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/domain/entities/product.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/domain/usecases/get_products_usecase.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/domain/usecases/search_products_usecase.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/presentation/bloc/products_bloc.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/presentation/bloc/products_event.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/presentation/bloc/products_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetProductsUseCase extends Mock implements GetProductsUseCase {}

class MockSearchProductsUseCase extends Mock implements SearchProductsUseCase {}

void main() {
  late MockGetProductsUseCase getProductsUseCase;
  late MockSearchProductsUseCase searchProductsUseCase;

  const List<Product> products = <Product>[
    Product(
      id: 1,
      title: 'USB-C Hub',
      description: '7-in-1 aluminum adapter',
      category: 'electronics',
      price: 45.0,
      rating: 4.6,
      ratingCount: 120,
    ),
  ];

  setUpAll(() {
    registerFallbackValue(const GetProductsParams());
    registerFallbackValue(const SearchProductsParams(query: ''));
  });

  setUp(() {
    getProductsUseCase = MockGetProductsUseCase();
    searchProductsUseCase = MockSearchProductsUseCase();
  });

  ProductsBloc buildBloc() => ProductsBloc(
    getProductsUseCase: getProductsUseCase,
    searchProductsUseCase: searchProductsUseCase,
  );

  group('ProductsBloc', () {
    blocTest<ProductsBloc, ProductsState>(
      'emits [loading, loaded] when ProductsRequested succeeds with items',
      build: () {
        when(() => getProductsUseCase(any())).thenAnswer(
          (_) async => const Right<Failure, List<Product>>(products),
        );
        return buildBloc();
      },
      act: (ProductsBloc bloc) => bloc.add(const ProductsRequested()),
      expect: () => const <ProductsState>[
        ProductsState(status: ProductsStatus.loading),
        ProductsState(status: ProductsStatus.loaded, products: products),
      ],
    );

    blocTest<ProductsBloc, ProductsState>(
      'emits [loading, empty] when ProductsSearched returns no items',
      build: () {
        when(() => searchProductsUseCase(any())).thenAnswer(
          (_) async => const Right<Failure, List<Product>>(<Product>[]),
        );
        return buildBloc();
      },
      act: (ProductsBloc bloc) => bloc.add(const ProductsSearched('unknown')),
      expect: () => const <ProductsState>[
        ProductsState(status: ProductsStatus.loading, searchQuery: 'unknown'),
        ProductsState(
          status: ProductsStatus.empty,
          searchQuery: 'unknown',
          products: <Product>[],
        ),
      ],
    );

    blocTest<ProductsBloc, ProductsState>(
      'emits [loading, failure] when ProductsRequested returns Failure',
      build: () {
        when(() => getProductsUseCase(any())).thenAnswer(
          (_) async =>
              const Left<Failure, List<Product>>(NetworkFailure('Offline')),
        );
        return buildBloc();
      },
      act: (ProductsBloc bloc) =>
          bloc.add(const ProductsRequested(forceRefresh: true)),
      expect: () => const <ProductsState>[
        ProductsState(status: ProductsStatus.loading),
        ProductsState(status: ProductsStatus.failure, errorMessage: 'Offline'),
      ],
    );
  });
}
