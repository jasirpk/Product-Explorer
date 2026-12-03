
import 'package:product_explorer/features/products/data/datasources/product_local_data_source.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;

  ProductRepositoryImpl(
      this._remoteDataSource,
      this._localDataSource,
      );

  @override
  Future<ProductResponse> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      final response = await _remoteDataSource.getProducts(
        limit: limit,
        skip: skip,
      );

      await _localDataSource.cacheProducts(response.products);

      return response;
    } catch (_) {
      final cachedProducts = _localDataSource.getCachedProducts();

      return _createCachedResponse(
        cachedProducts,
        limit: limit,
        skip: skip,
      );
    }
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    try {
      final product = await _remoteDataSource.getProductById(id);

      await _localDataSource.cacheProduct(product);

      return product;
    } catch (_) {
      final cachedProduct = _localDataSource.getCachedProduct(id);

      if (cachedProduct != null) {
        return cachedProduct;
      }

      final cachedProducts = _localDataSource.getCachedProducts();

      return cachedProducts.firstWhere(
            (product) => product.id == id,
        orElse: () => throw Exception(
          'Product is not available offline.',
        ),
      );
    }
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final products = await _remoteDataSource.searchProducts(query);

      await _localDataSource.cacheProducts(products);

      return products;
    } catch (_) {
      final normalizedQuery = query.trim().toLowerCase();

      return _localDataSource.getCachedProducts().where((product) {
        return product.title.toLowerCase().contains(normalizedQuery) ||
            product.description.toLowerCase().contains(normalizedQuery) ||
            product.category.toLowerCase().contains(normalizedQuery);
      }).toList();
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      return await _remoteDataSource.getCategories();
    } catch (_) {
      final products = _localDataSource.getCachedProducts();

      return products
          .map((product) => product.category)
          .where((category) => category.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
    }
  }

  @override
  Future<ProductResponse> getProductsByCategory(
      String category, {
        int limit = 20,
        int skip = 0,
      }) async {
    try {
      final response = await _remoteDataSource.getProductsByCategory(
        category,
        limit: limit,
        skip: skip,
      );

      await _localDataSource.cacheProducts(response.products);

      return response;
    } catch (_) {
      final cachedProducts = _localDataSource
          .getCachedProducts()
          .where((product) => product.category == category)
          .toList();

      return _createCachedResponse(
        cachedProducts,
        limit: limit,
        skip: skip,
      );
    }
  }

  ProductResponse _createCachedResponse(
      List<ProductModel> products, {
        required int limit,
        required int skip,
      }) {
    final start = skip.clamp(0, products.length);
    final end = (start + limit).clamp(0, products.length);

    return ProductResponse(
      products: products.sublist(start, end),
      total: products.length,
      skip: start,
      limit: limit,
    );
  }
}
