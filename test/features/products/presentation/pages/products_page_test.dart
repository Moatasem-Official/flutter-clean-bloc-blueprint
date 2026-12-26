import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_clean_bloc_blueprint/core/theme/app_theme.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/domain/entities/product.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/presentation/bloc/products_bloc.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/presentation/bloc/products_event.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/presentation/bloc/products_state.dart';
import 'package:flutter_clean_bloc_blueprint/features/products/presentation/pages/products_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProductsBloc extends MockBloc<ProductsEvent, ProductsState>
    implements ProductsBloc {}

void main() {
  late MockProductsBloc productsBloc;

  setUp(() {
    productsBloc = MockProductsBloc();
  });

  Widget wrapWidget() {
    return MaterialApp(
      theme: AppTheme.light,
      home: BlocProvider<ProductsBloc>.value(
        value: productsBloc,
        child: const ProductsPage(),
      ),
    );
  }

  testWidgets('renders product cards when state is loaded', (
    WidgetTester tester,
  ) async {
    when(() => productsBloc.state).thenReturn(
      const ProductsState(
        status: ProductsStatus.loaded,
        products: <Product>[
          Product(
            id: 10,
            title: 'Ergonomic Stand',
            description: 'Adjustable laptop riser',
            category: 'workspace',
            price: 39.5,
            rating: 4.9,
            ratingCount: 52,
          ),
        ],
      ),
    );

    await tester.pumpWidget(wrapWidget());

    expect(find.text('Ergonomic Stand'), findsOneWidget);
    expect(find.text('\$39.50'), findsOneWidget);
    expect(find.text('WORKSPACE'), findsOneWidget);
  });

  testWidgets('renders retry button and dispatches refresh on failure', (
    WidgetTester tester,
  ) async {
    when(() => productsBloc.state).thenReturn(
      const ProductsState(
        status: ProductsStatus.failure,
        errorMessage: 'Network unavailable',
      ),
    );

    await tester.pumpWidget(wrapWidget());

    expect(find.text('Network unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    verify(
      () => productsBloc.add(const ProductsRequested(forceRefresh: true)),
    ).called(1);
  });
}
