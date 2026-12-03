import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response.dart';

void main() {
  group('Product Model Tests', () {
    test('should parse product JSN correctly', () {
      final json = {
        'id': 1,
        'title': 'Test Product',
        'description': 'Test description',
        'category': 'beauty',
        'price': 99.99,
        'discountPercentage': 10,
        'rating': 4.5,
        'stock': 20,
        'brand': 'Test Brand',
        'tags': ['beaty'],
        'thumbnail': 'https://example.com/image.jpg',
        'images': ['https://example.come/image.jpg'],
        'reviews': [],
      };
      final product = ProductModel.fromJson(json);

      expect(product.id, 1);
      expect(product.title, "Test Product");
      expect(product.price, 99.99);
      expect(product.brand, 'Test Brand');
      expect(product.rating, 4.5);
    });
    test('should parse paginated product response', () {
      final json = {
        'products': [
          {'id': 1, 'title': 'Product one', 'price': 100},
        ],
        'total': 194,
        'skip': 0,
        'limit': 20,
      };

      final response = ProductResponse.fromJson(json);

      expect(response.products.length, 1);
      expect(response.total, 194);
      expect(response.limit, 20);
    });
  });
}
