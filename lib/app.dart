import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer/core/network/api_client.dart';
import 'package:product_explorer/core/theme/app_theme.dart';
import 'package:product_explorer/features/products/data/datasources/product_local_data_source.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/repositories/product_repository_impl.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_cubit.dart';
import 'package:product_explorer/features/products/presentation/screens/product_list_screen.dart';

class ProductExploreApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ApiClient>(
      create: (_) => ApiClient(),
      dispose: (client) => client.close(),
      child: RepositoryProvider<ProductLocalDataSource>(
        create: (_) => ProductLocalDataSource(Hive.box('product_cache')),
        child: RepositoryProvider<ProductRepositoryImpl>(
          create: (context) => ProductRepositoryImpl(
            ProductRemoteDataSource(context.read<ApiClient>()),
            context.read<ProductLocalDataSource>(),
          ),
          child: BlocProvider(
            create: (context) =>
                ProductCubit(context.read<ProductRepositoryImpl>())
                  ..loadProducts(),
            child: MaterialApp(
              title: 'Product Explorer',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              home: const ProductListScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
