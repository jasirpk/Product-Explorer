import 'package:product_explorer/core/constants/api_constants.dart';
import 'package:product_explorer/core/network/api_client.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response.dart';

class ProductRemoteDataSource {
  final ApiClient apiClient;

  ProductRemoteDataSource(this.apiClient);

  // Product Response
  Future<ProductResponse> getProducts({
    int limit = ApiConstants.pageSize,
    int skip = 0,
  }) async {
    final response = await apiClient.get(
      '${ApiConstants.products}?limit=$limit&skip=$skip',
    );

    return ProductResponse.fromJson(response);
  }

  // Product Details
  Future<ProductModel> getProductById(int id) async {
    final response = await apiClient.get(ApiConstants.productDetails(id));

    return ProductModel.fromJson(response);
  }

  // Product Search
  Future<List<ProductModel>> searchProducts(String query) async {
    final response = await apiClient.get(
      '/products/search?q=${Uri.encodeQueryComponent(query)}',
    );

    final productResponse = ProductResponse.fromJson(response);

    return productResponse.products;
  }

  Future<List<String>> getCategories() async {
    final response = await apiClient.get('/products/category-list');

    return (response['categories'] as List<dynamic>)
        .map((category) => category.toString())
        .toList();
  }

  Future<ProductResponse> getProductsByCategory(
    String category, {
    int limit = ApiConstants.pageSize,
    int skip = 0,
  }) async {
    final encodedCategory = Uri.encodeComponent(category);
    final response = await apiClient.get(
      'products/category/$encodedCategory?limit=$limit&skip=$skip',
    );
    return ProductResponse.fromJson(response);
  }
}
