import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/app.dart';
import 'package:product_explorer/features/products/presentation/screens/product_list_screen.dart';

void main() {
  testWidgets('Product Explorer app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ProductExploreApp());

    // Verify MaterialApp is created.
    expect(find.byType(MaterialApp), findsOneWidget);

    // Verify the application title.
    final app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );

    expect(app.title, 'Product Explorer');

    // Verify the product listing screen is displayed.
    expect(find.byType(ProductListScreen), findsOneWidget);
  });
}