import 'package:equatable/equatable.dart';

sealed class ProductsEvent extends Equatable {
  const ProductsEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Loads products initially or forces a fresh remote fetch on pull-to-refresh.
final class ProductsRequested extends ProductsEvent {
  const ProductsRequested({this.forceRefresh = false});

  final bool forceRefresh;

  @override
  List<Object?> get props => <Object?>[forceRefresh];
}

/// Filters products based on the search bar input.
final class ProductsSearched extends ProductsEvent {
  const ProductsSearched(this.query);

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}
