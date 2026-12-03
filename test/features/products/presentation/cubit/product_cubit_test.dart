import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_state.dart';

class MockProductRepository extends Mock implements ProductRepository {}

ProductModel createProduct() {
  return const ProductModel(
    id: 1,
    title: 'Test Product',
    description: 'Test description',
    category: 'beauty',
    price: 99.99,
    discountPercentage: 10,
    rating: 4.5,
    stock: 20,
    tags: [],
    brand: 'Test Brand',
    sku: 'TEST-001',
    weight: 1,
    warrantyInformation: '',
    shippingInformation: '',
    availabilityStatus: 'In Stock',
    images: [],
    thumbnail: '',
    returnPolicy: '',
    minimumOrderQuantity: 1,
    reviews: [],
  );
}

void main() {
  late MockProductRepository repository;

  setUp(() {
    repository = MockProductRepository();
  });
  group('ProductCubit', () {
    blocTest<ProductCubit, ProductState>(
      'emits loading and success when products are fetched',
      build: () {
        when(
          () => repository.getProducts(
            limit: any(named: 'limit'),
            skip: any(named: 'skip'),
          ),
        ).thenAnswer(
          (_) async => ProductResponse(
            products: [createProduct()],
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
        ProductSuccess(
          products: [createProduct()],
          total: 1,
          skip: 1,
          hasReachedMax: true,
        ),
      ],
    );

    blocTest<ProductCubit, ProductState>(
      'emits loading and empty when no products exist',
      build: () {
        when(
          () => repository.getProducts(
            limit: any(named: 'limit'),
            skip: any(named: 'skip'),
          ),
        ).thenAnswer(
          (_) async =>
              const ProductResponse(products: [], total: 0, skip: 0, limit: 20),
        );

        return ProductCubit(repository);
      },
      act: (cubit) => cubit.loadProducts(),
      expect: () => [const ProductLoading(), const ProductEmpty()],
    );

    blocTest<ProductCubit, ProductState>(
      'emits loading and error when API fails',
      build: () {
        when(
          () => repository.getProducts(
            limit: any(named: 'limit'),
            skip: any(named: 'skip'),
          ),
        ).thenThrow(Exception('Network error'));

        return ProductCubit(repository);
      },
      act: (cubit) => cubit.loadProducts(),
      expect: () => [
        const ProductLoading(),
        const ProductError('Network error'),
      ],
    );
  });
}
