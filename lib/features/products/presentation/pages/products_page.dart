import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/products_bloc.dart';
import '../bloc/products_event.dart';
import '../bloc/products_state.dart';
import '../widgets/product_card.dart';
import '../widgets/products_status_views.dart';

/// Main catalog screen wired to [ProductsBloc].
class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductsBloc bloc = context.read<ProductsBloc>();

    return Scaffold(
      appBar: AppBar(title: const Text('Clean BLoC Catalog')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              key: const Key('products_search_field'),
              onChanged: (String query) => bloc.add(ProductsSearched(query)),
              decoration: InputDecoration(
                hintText: 'Search products or categories...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<ProductsBloc, ProductsState>(
              builder: (BuildContext context, ProductsState state) {
                return switch (state.status) {
                  ProductsStatus.initial ||
                  ProductsStatus.loading => const ProductsLoadingView(),
                  ProductsStatus.failure => ProductsErrorView(
                    message: state.errorMessage ?? 'Something went wrong.',
                    onRetry: () =>
                        bloc.add(const ProductsRequested(forceRefresh: true)),
                  ),
                  ProductsStatus.empty => ProductsEmptyView(
                    onReset: () =>
                        bloc.add(const ProductsRequested(forceRefresh: true)),
                  ),
                  ProductsStatus.loaded => RefreshIndicator(
                    onRefresh: () async {
                      bloc.add(const ProductsRequested(forceRefresh: true));
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.products.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (BuildContext context, int index) {
                        return ProductCard(product: state.products[index]);
                      },
                    ),
                  ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
