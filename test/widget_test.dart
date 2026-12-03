
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/app.dart';
import 'package:product_explorer/features/products/presentation/screens/product_list_screen.dart';

void main() {
  late Directory tempDirectory;

  setUpAll(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'product_explorer_test_',
    );

    Hive.init(tempDirectory.path);
    await Hive.openBox('product_cache');
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  testWidgets('Product Explorer app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ProductExploreApp());

    expect(find.byType(MaterialApp), findsOneWidget);

    final app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );

    expect(app.title, 'Product Explorer');
    expect(find.byType(ProductListScreen), findsOneWidget);
  });
}
