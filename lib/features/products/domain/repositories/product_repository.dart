import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response.dart';

abstract class ProductRepository {
  Future<ProductResponse> getProducts({int limit = 20, int skip = 0});
  Future<ProductModel> getProductById(int id);
  Future<List<ProductModel>> searchProducts(String query);
  Future<List<String>> getCategories();

  Future<ProductResponse> getProductsByCategory(
    String category, {
    int limit = 20,
    int skip = 0,
  });
}
