import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:product_explorer/features/products/data/datasources/product_local_data_source.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response.dart';
import 'package:product_explorer/features/products/data/repositories/product_repository_impl.dart';

class MockProductRemoteDataSource extends Mock
    implements ProductRemoteDataSource {}

class MockProductLocalDataSource extends Mock
    implements ProductLocalDataSource {}

void main() {
  late MockProductRemoteDataSource remoteDataSource;
  late MockProductLocalDataSource localDataSource;
  late ProductRepositoryImpl repository;

  late ProductModel product;
  late ProductResponse response;

  setUp(() {
    remoteDataSource = MockProductRemoteDataSource();
    localDataSource = MockProductLocalDataSource();

    repository = ProductRepositoryImpl(remoteDataSource, localDataSource);

    product = ProductModel.fromJson({
      'id': 1,
      'title': 'Test Product',
      'description': 'Test description',
      'category': 'smartphones',
      'price': 500,
      'discountPercentage': 10,
      'rating': 4.5,
      'stock': 20,
      'tags': [],
      'brand': 'Test Brand',
      'sku': 'TEST-001',
      'weight': 1,
      'warrantyInformation': '1 year warranty',
      'shippingInformation': 'Free shipping',
      'availabilityStatus': 'In Stock',
      'images': [],
      'thumbnail': '',
      'returnPolicy': '30 days return',
      'minimumOrderQuantity': 1,
      'reviews': [],
    });

    response = ProductResponse(
      products: [product],
      total: 1,
      skip: 0,
      limit: 20,
    );
  });

  group('getProducts', () {
    test('returns products from API and caches them', () async {
      when(() => remoteDataSource.getProducts(limit: 20, skip: 0))
          .thenAnswer((_) async => response);

      when(() => localDataSource.cacheProducts(any())).thenAnswer((_) async {});

      final result = await repository.getProducts();

      expect(result.products, [product]);
      expect(result.total, 1);

      verify(() => localDataSource.cacheProducts([product])).called(1);
    });

    test('returns cached products when API fails', () async {
      when(() => remoteDataSource.getProducts(limit: 20, skip: 0))
          .thenThrow(Exception('Network error'));

      when(() => localDataSource.getCachedProducts()).thenReturn([product]);

      final result = await repository.getProducts();

      expect(result.products, [product]);
      expect(result.total, 1);
    });
  });

  group('getProductById', () {
    test('fetches product from API and caches it', () async {
      when(() => remoteDataSource.getProductById(1))
          .thenAnswer((_) async => product);

      when(() => localDataSource.cacheProduct(product))
          .thenAnswer((_) async {});

      final result = await repository.getProductById(1);

      expect(result.id, 1);
      expect(result.title, 'Test Product');

      verify(() => localDataSource.cacheProduct(product)).called(1);
    });

    test('returns cached product when API fails', () async {
      when(() => remoteDataSource.getProductById(1))
          .thenThrow(Exception('Network error'));

      when(() => localDataSource.getCachedProduct(1)).thenReturn(product);

      final result = await repository.getProductById(1);

      expect(result.id, 1);
      expect(result.title, 'Test Product');
    });
  });
}
