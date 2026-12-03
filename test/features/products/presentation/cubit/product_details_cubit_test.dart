import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_details_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_details_state.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late Completer<ProductModel> firstRequest;
  late MockProductRepository repository;
  late ProductModel product;
  late ProductModel secondProduct;

  ProductModel createProduct(int id, String title) {
    return ProductModel.fromJson({
      'id': id,
      'title': title,
      'description': 'Test description',
      'category': 'smartphones',
      'price': 500,
      'discountPercentage': 10,
      'rating': 4.5,
      'stock': 20,
      'tags': [],
      'brand': 'Test Brand',
      'sku': 'TEST-$id',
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
  }

  setUp(() {
    repository = MockProductRepository();

    product = createProduct(1, 'Test Product');
    secondProduct = createProduct(2, 'Second Product');
  });

  group('ProductDetailsCubit', () {
    test('initial state should be ProductDetailsInitial', () {
      final cubit = ProductDetailsCubit(repository);

      expect(cubit.state, const ProductDetailsInitial());

      cubit.close();
    });

    blocTest<ProductDetailsCubit, ProductDetailsState>(
      'emits Loading and Success when product loads successfully',
      build: () {
        when(() => repository.getProductById(1))
            .thenAnswer((_) async => product);

        return ProductDetailsCubit(repository);
      },
      act: (cubit) => cubit.loadProduct(1),
      expect: () => [
        const ProductDetailsLoading(),
        ProductDetailsSuccess(product),
      ],
      verify: (_) {
        verify(() => repository.getProductById(1)).called(1);
      },
    );

    blocTest<ProductDetailsCubit, ProductDetailsState>(
      'emits Loading and Error when product loading fails',
      build: () {
        when(() => repository.getProductById(1))
            .thenThrow(Exception('Network error'));

        return ProductDetailsCubit(repository);
      },
      act: (cubit) => cubit.loadProduct(1),
      expect: () => [
        const ProductDetailsLoading(),
        const ProductDetailsError('Network error'),
      ],
    );

    blocTest<ProductDetailsCubit, ProductDetailsState>(
      'retries loading the previously requested product',
      build: () {
        var callCount = 0;

        when(() => repository.getProductById(1)).thenAnswer((_) async {
          callCount++;

          if (callCount == 1) {
            throw Exception('Network error');
          }

          return product;
        });

        return ProductDetailsCubit(repository);
      },
      act: (cubit) async {
        await cubit.loadProduct(1);
        await cubit.retry();
      },
      expect: () => [
        const ProductDetailsLoading(),
        const ProductDetailsError('Network error'),
        const ProductDetailsLoading(),
        ProductDetailsSuccess(product),
      ],
      verify: (_) {
        verify(() => repository.getProductById(1)).called(2);
      },
    );

    blocTest<ProductDetailsCubit, ProductDetailsState>(
      'ignores an outdated request when another product is selected',
      build: () {
        firstRequest = Completer<ProductModel>();

        when(() => repository.getProductById(1))
            .thenAnswer((_) => firstRequest.future);

        when(() => repository.getProductById(2))
            .thenAnswer((_) async => secondProduct);

        return ProductDetailsCubit(repository);
      },
      act: (cubit) async {
        final oldRequest = cubit.loadProduct(1);

        await cubit.loadProduct(2);

        // Complete the older request after product 2 has loaded.
        firstRequest.complete(product);

        await oldRequest;
      },
      expect: () => [
        const ProductDetailsLoading(),
        ProductDetailsSuccess(secondProduct),
      ],
    );
  });
}
