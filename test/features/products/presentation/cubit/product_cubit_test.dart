import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_state.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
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

    // No categories means category-image requests are skipped.
    when(() => repository.getCategories()).thenAnswer((_) async => []);
  });

  group('ProductCubit', () {
    test('initial state should be ProductInitial', () {
      final cubit = ProductCubit(repository);

      expect(cubit.state, const ProductInitial());

      cubit.close();
    });

    blocTest<ProductCubit, ProductState>(
      'emits Loading and Success when products load successfully',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0)).thenAnswer(
          (_) async => ProductResponse(
            products: [product],
            total: 1,
            skip: 0,
            limit: 20,
          ),
        );

        return ProductCubit(repository);
      },
      act: (cubit) => cubit.loadProducts(),
      expect: () => [
        const ProductLoading(),
        isA<ProductSuccess>()
            .having((state) => state.products.length, 'product count', 1)
            .having((state) => state.total, 'total', 1)
            .having((state) => state.hasReachedMax, 'reached max', true),
      ],
      verify: (_) {
        verify(() => repository.getCategories()).called(1);
        verify(() => repository.getProducts(limit: 20, skip: 0)).called(1);
      },
    );

    blocTest<ProductCubit, ProductState>(
      'emits Loading and Empty when API returns no products',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0)).thenAnswer(
          (_) async =>
              const ProductResponse(products: [], total: 0, skip: 0, limit: 20),
        );

        return ProductCubit(repository);
      },
      act: (cubit) => cubit.loadProducts(),
      expect: () => [const ProductLoading(), const ProductEmpty()],
    );

    blocTest<ProductCubit, ProductState>(
      'emits Loading and Error when product loading fails',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0))
            .thenThrow(Exception('Network error'));

        return ProductCubit(repository);
      },
      act: (cubit) => cubit.loadProducts(),
      expect: () => [
        const ProductLoading(),
        const ProductError('Network error'),
      ],
    );

    blocTest<ProductCubit, ProductState>(
      'loads the next page and appends products',
      build: () {
        var callCount = 0;

        when(() => repository.getProducts(limit: 20, skip: any(named: 'skip')))
            .thenAnswer((_) async {
              callCount++;

              if (callCount == 1) {
                return ProductResponse(
                  products: [product],
                  total: 2,
                  skip: 0,
                  limit: 20,
                );
              }

              return ProductResponse(
                products: [secondProduct],
                total: 2,
                skip: 1,
                limit: 20,
              );
            });

        return ProductCubit(repository);
      },
      act: (cubit) async {
        await cubit.loadProducts();
        await cubit.loadMore();
      },
      expect: () => [
        const ProductLoading(),
        isA<ProductSuccess>()
            .having((state) => state.products.length, 'initial count', 1)
            .having((state) => state.hasReachedMax, 'reached max', false),
        isA<ProductSuccess>().having(
          (state) => state.isLoadingMore,
          'loading more',
          true,
        ),
        isA<ProductSuccess>()
            .having((state) => state.products.length, 'updated count', 2)
            .having((state) => state.skip, 'updated skip', 2)
            .having((state) => state.hasReachedMax, 'reached max', true),
      ],
    );
  });
}
