import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/repositories/product_repository_impl.dart';
import 'package:product_explorer/features/products/presentation/screens/product_details_screen.dart';

class MockProductRepository extends Mock implements ProductRepositoryImpl {}

void main() {
  late MockProductRepository repository;

  final product = ProductModel.fromJson({
    'id': 1,
    'title': 'Test Smartphone',
    'description': 'A smartphone for widget testing.',
    'category': 'smartphones',
    'price': 499.99,
    'discountPercentage': 10.0,
    'rating': 4.5,
    'stock': 25,
    'tags': ['electronics', 'smartphone'],
    'brand': 'Test Brand',
    'sku': 'TEST-001',
    'weight': 200,
    'warrantyInformation': '1 year warranty',
    'shippingInformation': 'Ships in 2 days',
    'availabilityStatus': 'In Stock',
    'images': [
      'https://example.com/image1.jpg',
      'https://example.com/image2.jpg',
    ],
    'thumbnail': 'https://example.com/thumbnail.jpg',
    'returnPolicy': '30 days return policy',
    'minimumOrderQuantity': 1,
    'reviews': [
      {
        'rating': 5,
        'comment': 'Excellent product',
        'date': '2026-01-15T00:00:00.000Z',
        'reviewerName': 'John',
        'reviewerEmail': 'john@example.com',
      },
      {
        'rating': 4,
        'comment': 'Good quality',
        'date': '2026-01-20T00:00:00.000Z',
        'reviewerName': 'Alex',
        'reviewerEmail': 'alex@example.com',
      },
    ],
  });

  setUp(() {
    repository = MockProductRepository();
  });

  Widget createTestWidget() {
    return MaterialApp(
      home: RepositoryProvider<ProductRepositoryImpl>.value(
        value: repository,
        child: const ProductDetailsScreen(productId: 1),
      ),
    );
  }

  Future<void> pumpProductScreen(WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  group('ProductDetailsScreen Widget Tests', () {
    testWidgets('shows loading indicator while fetching product', (
      tester,
    ) async {
      final completer = Completer<ProductModel>();

      when(() => repository.getProductById(1))
          .thenAnswer((_) => completer.future);

      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(product);
    });

    testWidgets('shows product details after successful loading', (
      tester,
    ) async {
      when(() => repository.getProductById(1)).thenAnswer((_) async => product);

      await pumpProductScreen(tester);

      expect(find.text('Test Smartphone'), findsOneWidget);
      expect(find.text('SMARTPHONES'), findsOneWidget);
      expect(find.text('4.5'), findsNWidgets(2));
      expect(find.text('25 in stock'), findsOneWidget);
    });

    testWidgets('shows product price and discount', (tester) async {
      when(() => repository.getProductById(1)).thenAnswer((_) async => product);

      await pumpProductScreen(tester);

      expect(find.text('\$499.99'), findsOneWidget);
      expect(find.text('10% OFF'), findsOneWidget);
    });

    testWidgets('shows product description and information', (tester) async {
      when(() => repository.getProductById(1)).thenAnswer((_) async => product);

      await pumpProductScreen(tester);

      expect(find.text('Description'), findsOneWidget);
      expect(find.text('A smartphone for widget testing.'), findsOneWidget);

      expect(find.text('Product Information'), findsOneWidget);
      expect(find.text('Test Brand'), findsOneWidget);
      expect(find.text('TEST-001'), findsOneWidget);
      expect(find.text('1 year warranty'), findsOneWidget);
    });

    testWidgets('shows customer reviews', (tester) async {
      when(() => repository.getProductById(1)).thenAnswer((_) async => product);

      await pumpProductScreen(tester);

      await tester.scrollUntilVisible(
        find.text('Customer Reviews'),
        400,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Customer Reviews'), findsOneWidget);
      expect(find.text('Excellent product'), findsOneWidget);
      expect(find.text('Good quality'), findsOneWidget);
      expect(find.text('John'), findsOneWidget);
      expect(find.text('Alex'), findsOneWidget);
      expect(find.text('2 reviews'), findsOneWidget);
    });

    testWidgets('shows error message and retry button', (tester) async {
      when(() => repository.getProductById(1))
          .thenThrow(Exception('Unable to load product'));

      await pumpProductScreen(tester);

      expect(find.textContaining('Unable to load product'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('retry button fetches product again', (tester) async {
      var requestCount = 0;

      when(() => repository.getProductById(1)).thenAnswer((_) async {
        requestCount++;

        if (requestCount == 1) {
          throw Exception('Network error');
        }

        return product;
      });

      await pumpProductScreen(tester);

      expect(find.text('Retry'), findsOneWidget);
      expect(requestCount, 1);

      await tester.tap(find.text('Retry'));

      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(requestCount, 2);
      expect(find.text('Test Smartphone'), findsOneWidget);
    });
  });
}
