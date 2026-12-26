import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/search_products_usecase.dart';
import 'products_event.dart';
import 'products_state.dart';

/// Coordinates catalog loading, pull-to-refresh, and search state transitions.
class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc({
    required GetProductsUseCase getProductsUseCase,
    required SearchProductsUseCase searchProductsUseCase,
  }) : _getProductsUseCase = getProductsUseCase,
       _searchProductsUseCase = searchProductsUseCase,
       super(const ProductsState()) {
    on<ProductsRequested>(_onProductsRequested);
    on<ProductsSearched>(_onProductsSearched);
  }

  final GetProductsUseCase _getProductsUseCase;
  final SearchProductsUseCase _searchProductsUseCase;

  Future<void> _onProductsRequested(
    ProductsRequested event,
    Emitter<ProductsState> emit,
  ) async {
    emit(state.copyWith(status: ProductsStatus.loading, clearError: true));

    final Either<Failure, List<Product>> result = await _getProductsUseCase(
      GetProductsParams(forceRefresh: event.forceRefresh),
    );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: ProductsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (List<Product> products) => emit(
        state.copyWith(
          status: products.isEmpty
              ? ProductsStatus.empty
              : ProductsStatus.loaded,
          products: products,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onProductsSearched(
    ProductsSearched event,
    Emitter<ProductsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ProductsStatus.loading,
        searchQuery: event.query,
        clearError: true,
      ),
    );

    final Either<Failure, List<Product>> result = await _searchProductsUseCase(
      SearchProductsParams(query: event.query),
    );

    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: ProductsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (List<Product> products) => emit(
        state.copyWith(
          status: products.isEmpty
              ? ProductsStatus.empty
              : ProductsStatus.loaded,
          products: products,
          clearError: true,
        ),
      ),
    );
  }
}
