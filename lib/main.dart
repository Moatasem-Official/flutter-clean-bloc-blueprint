import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'features/products/presentation/bloc/products_bloc.dart';
import 'features/products/presentation/bloc/products_event.dart';
import 'features/products/presentation/pages/products_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initServiceLocator();
  runApp(const CleanBlocBlueprintApp());
}

class CleanBlocBlueprintApp extends StatelessWidget {
  const CleanBlocBlueprintApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Clean BLoC Blueprint',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: BlocProvider<ProductsBloc>(
        create: (_) => sl<ProductsBloc>()..add(const ProductsRequested()),
        child: const ProductsPage(),
      ),
    );
  }
}
