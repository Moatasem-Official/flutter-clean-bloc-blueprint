import '../../../../core/error/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getCachedProducts();
  Future<void> cacheProducts(List<ProductModel> products);
}

/// Lightweight in-memory cache keeping the blueprint self-contained and offline-testable.
class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  List<ProductModel> _cachedProducts = const <ProductModel>[];

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    if (_cachedProducts.isEmpty) {
      throw const CacheException(message: 'No cached products found.');
    }
    return _cachedProducts;
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    _cachedProducts = List<ProductModel>.unmodifiable(products);
  }
}
