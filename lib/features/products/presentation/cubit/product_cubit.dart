import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository _repository;

  static const int _pageSize = 20;

  ProductCubit(this._repository) : super(const ProductInitial());

  // Fetch Initial products

  Future<void> loadProducts() async {
    emit(const ProductLoading());

    try {
      final response = await _repository.getProducts(limit: _pageSize, skip: 0);

      if (response.products.isEmpty) {
        emit(const ProductEmpty());
        return;
      }
      emit(
        ProductSuccess(
          products: response.products,
          total: response.total,
          skip: response.products.length,
          hasReachedMax: response.products.length >= response.total,
        ),
      );
    } catch (e) {
      emit(ProductError(_errorMessage(e)));
    }
  }

  // Retry failed request

  Future<void> retry() async {
    await loadProducts();
  }

  Future<void> retryPagination() async {
    await loadMore();
  }

  // Load next page

  Future<void> loadMore() async {
    final currentState = state;

    if (currentState is! ProductSuccess) return;

    if (currentState.isLoadingMore || currentState.hasReachedMax) {
      return;
    }
    emit(_copyWith(currentState, isLoadingMore: true));

    try {
      final response = await _repository.getProducts(
        limit: _pageSize,
        skip: currentState.skip,
      );

      final updateProducts = [...currentState.products, ...response.products];

      emit(
        ProductSuccess(
          products: updateProducts,
          total: response.total,
          skip: currentState.skip + response.products.length,
          hasReachedMax:
              currentState.skip + response.products.length >= response.total ||
              response.products.isEmpty,
        ),
      );
    } catch (e) {
      emit(
        _copyWith(
          currentState,
          isLoadingMore: false,
          paginationError: _errorMessage(e),
        ),
      );
    }
  }

  // Search products

  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      await loadProducts();
      return;
    }
    emit(const ProductLoading());

    try {
      final products = await _repository.searchProducts(query.trim());

      if (products.isEmpty) {
        emit(const ProductEmpty());
        return;
      }
      emit(
        ProductSuccess(
          products: products,
          total: products.length,
          skip: products.length,
          hasReachedMax: true,
        ),
      );
    } catch (e) {
      emit(ProductError(_errorMessage(e)));
    }
  }

  ProductSuccess _copyWith(
    ProductSuccess current, {
    bool? isLoadingMore,
    String? paginationError,
  }) {
    return ProductSuccess(
      products: current.products,
      total: current.total,
      skip: current.skip,
      isLoadingMore: isLoadingMore ?? current.isLoadingMore,
      hasReachedMax: current.hasReachedMax,
      paginationError: paginationError,
    );
  }

  String _errorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
