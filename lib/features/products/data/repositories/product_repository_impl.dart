import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;

  ProductRepositoryImpl(this._remoteDataSource);
  @override
  Future<ProductResponse> getProducts({int limit = 20, int skip = 0}) {
    return _remoteDataSource.getProducts(limit: limit, skip: skip);
  }

  @override
  Future<ProductModel> getProductById(int id) {
    return _remoteDataSource.getProductById(id);
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) {
    return _remoteDataSource.searchProducts(query);
  }

  @override
  Future<List<String>> getCategories() {
    return _remoteDataSource.getCategories();
  }

  @override
  Future<ProductResponse> getProductsByCategory(
    String category, {
    int limit = 20,
    int skip = 0,
  }) {
    return _remoteDataSource.getProductsByCategory(
      category,
      limit: limit,
      skip: skip,
    );
  }
}
