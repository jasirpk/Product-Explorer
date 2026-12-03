import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/models/product_response.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_cubit.dart';
import 'package:product_explorer/features/products/presentation/screens/product_list_screen.dart';
import 'package:product_explorer/features/products/presentation/widgets/product_card.dart';
import 'package:product_explorer/features/products/presentation/widgets/product_status_view.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository repository;
  late ProductModel product;

  ProductModel createProduct() {
    return ProductModel.fromJson({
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
      'thumbnail': 'https://example.com/test.jpg',
      'returnPolicy': '30 days return',
      'minimumOrderQuantity': 1,
      'reviews': [],
    });
  }

  setUp(() {
    repository = MockProductRepository();
    product = createProduct();

    when(() => repository.getCategories()).thenAnswer((_) async => []);
  });

  Future<ProductCubit> createCubit({required ProductResponse response}) async {
    when(() => repository.getProducts(limit: 20, skip: 0))
        .thenAnswer((_) async => response);

    final cubit = ProductCubit(repository);
    await cubit.loadProducts();

    return cubit;
  }

  Future<void> pumpScreen(WidgetTester tester, ProductCubit cubit) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ProductCubit>.value(
          value: cubit,
          child: const ProductListScreen(),
        ),
      ),
    );
  }

  group('ProductListScreen Widget Tests', () {
    testWidgets('displays header and search field', (tester) async {
      final cubit = ProductCubit(repository);

      await pumpScreen(tester, cubit);

      expect(find.text('PRODUCT EXPLORER'), findsOneWidget);
      expect(find.text('Discover Products'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      await cubit.close();
    });

    testWidgets('displays loading indicator initially', (tester) async {
      final cubit = ProductCubit(repository);

      await pumpScreen(tester, cubit);

      expect(find.byType(ProductLoadingView), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await cubit.close();
    });

    testWidgets('displays empty state when no products exist', (tester) async {
      final cubit = await createCubit(
        response: const ProductResponse(
          products: [],
          total: 0,
          skip: 0,
          limit: 20,
        ),
      );

      await pumpScreen(tester, cubit);

      expect(find.byType(ProductEmptyView), findsOneWidget);
      expect(find.text('No products found'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('displays error message and retry button', (tester) async {
      when(() => repository.getProducts(limit: 20, skip: 0))
          .thenThrow(Exception('Network error'));

      final cubit = ProductCubit(repository);
      await cubit.loadProducts();

      await pumpScreen(tester, cubit);

      expect(find.byType(ProductErrorView), findsOneWidget);
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Network error'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('displays product card information', (tester) async {
      final cubit = await createCubit(
        response: ProductResponse(
          products: [product],
          total: 1,
          skip: 0,
          limit: 20,
        ),
      );

      await pumpScreen(tester, cubit);

      expect(find.byType(ProductCard), findsOneWidget);
      expect(find.text('Test Product'), findsOneWidget);
      expect(find.text('SMARTPHONES'), findsOneWidget);
      expect(find.text('4.5'), findsOneWidget);
      expect(find.text('\$500.00'), findsOneWidget);
      expect(find.text('10% OFF'), findsOneWidget);

      await cubit.close();
    });
  });
}
