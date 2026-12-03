import 'package:hive_flutter/hive_flutter.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';

class ProductLocalDataSource {
  final Box _cacheBox;

  ProductLocalDataSource(this._cacheBox);

  // Cache the product list.
  Future<void> cacheProducts(List<ProductModel> products) async {
    final existingProducts = getCachedProducts();

    final mergedProducts = {
      for (final product in existingProducts) product.id: product,
      for (final product in products) product.id: product,
    };

    final productJson = mergedProducts.values
        .map((product) => _toJson(product))
        .toList();

    await _cacheBox.put('products', productJson);
  }  // Retrieve the cached product list.
  List<ProductModel> getCachedProducts() {
    final cachedData = _cacheBox.get('products');

    if (cachedData == null) return [];

    return (cachedData as List)
        .map(
          (item) =>
              ProductModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  // Cache an individual product.
  Future<void> cacheProduct(ProductModel product) async {
    await _cacheBox.put('product_${product.id}', _toJson(product));
  }

  // Retrieve an individual cached product.
  ProductModel? getCachedProduct(int id) {
    final cachedData = _cacheBox.get('product_$id');

    if (cachedData == null) return null;

    return ProductModel.fromJson(Map<String, dynamic>.from(cachedData as Map));
  }

  // Convert ProductModel into JSON-compatible data.
  Map<String, dynamic> _toJson(ProductModel product) {
    return {
      'id': product.id,
      'title': product.title,
      'description': product.description,
      'category': product.category,
      'price': product.price,
      'discountPercentage': product.discountPercentage,
      'rating': product.rating,
      'stock': product.stock,
      'tags': product.tags,
      'brand': product.brand,
      'sku': product.sku,
      'weight': product.weight,
      'warrantyInformation': product.warrantyInformation,
      'shippingInformation': product.shippingInformation,
      'availabilityStatus': product.availabilityStatus,
      'images': product.images,
      'thumbnail': product.thumbnail,
      'returnPolicy': product.returnPolicy,
      'minimumOrderQuantity': product.minimumOrderQuantity,
      'reviews': product.reviews.map((review) {
        return {
          'rating': review.rating,
          'comment': review.comment,
          'date': review.date,
          'reviewerName': review.reviewerName,
          'reviewerEmail': review.reviewerEmail,
        };
      }).toList(),
    };
  }
}
