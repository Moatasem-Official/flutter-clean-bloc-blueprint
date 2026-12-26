import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/product.dart';

/// Domain-layer repository contract abstracting remote and cached product sources.
abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts({
    bool forceRefresh = false,
  });

  Future<Either<Failure, List<Product>>> searchProducts(String query);
}
