import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> fetchProducts();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  final DioClient _dioClient;

  @override
  Future<List<ProductModel>> fetchProducts() async {
    final Response<dynamic> response = await _dioClient.get(
      ApiEndpoints.products,
    );

    final dynamic rawData = response.data;
    if (rawData is! List<dynamic>) {
      throw const ServerException(
        message: 'Unexpected response format from products endpoint.',
      );
    }

    return rawData
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList(growable: false);
  }
}
