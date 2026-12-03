import 'package:flutter_bloc/flutter_bloc.dart';

import 'dart:async';

import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRepository _repository;

  static const int _pageSize = 20;

  List<String> _categories = [];
  Map<String, String> _categoryImages = {};
  bool _isLoadingCategoryImages = false;
  bool _hasLoadedCategoryImages = false;
  String? _selectedCategory;
  String _searchQuery = '';

  // Prevent older requests from overwriting newer results.
  int _requestId = 0;

  ProductCubit(this._repository) : super(const ProductInitial());

  Future<void> _loadCategories() async {
    if (_categories.isNotEmpty) return;

    try {
      _categories = await _repository.getCategories();
    } catch (_) {
      _categories = [];
    }
  }

  Future<void> _loadCategoryImages() async {
    if (_isLoadingCategoryImages ||
        _hasLoadedCategoryImages ||
        _categories.isEmpty) {
      return;
    }

    _isLoadingCategoryImages = true;

    try {
      final results = await Future.wait(
        _categories.map((category) async {
          try {
            final response = await _repository.getProductsByCategory(
              category,
              limit: 1,
              skip: 0,
            );

            if (response.products.isNotEmpty) {
              return MapEntry(category, response.products.first.thumbnail);
            }
          } catch (_) {
            // Ignore individual category image failures.
          }

          return null;
        }),
      );

      _categoryImages = {
        for (final result in results)
          if (result != null && result.value.isNotEmpty)
            result.key: result.value,
      };

      _hasLoadedCategoryImages = true;

      // Update the UI only if the product list is already displayed.
      if (!isClosed && state is ProductSuccess) {
        final current = state as ProductSuccess;

        emit(_copyWith(current, categoryImages: _categoryImages));
      }
    } finally {
      _isLoadingCategoryImages = false;
    }
  }

  // Initial product loading / refresh.
  Future<void> loadProducts() async {
    _selectedCategory = null;
    _searchQuery = '';

    final requestId = ++_requestId;

    emit(const ProductLoading());

    await _loadCategories();
    if (requestId != _requestId) return;

    unawaited(_loadCategoryImages());

    try {
      final response = await _repository.getProducts(limit: _pageSize, skip: 0);

      if (requestId != _requestId) return;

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
          categories: _categories,
          selectedCategory: _selectedCategory,
          categoryImages: _categoryImages,
        ),
      );
    } catch (e) {
      if (requestId != _requestId) return;
      emit(ProductError(_errorMessage(e)));
    }
  }

  // Retry failed initial request.
  Future<void> retry() async {
    await _fetchCurrentSelection();
  }

  // Retry failed pagination request.
  Future<void> retryPagination() async {
    await loadMore();
  }

  // Select a category. Pass null to select All Products.
  Future<void> selectCategory(String? category) async {
    if (_selectedCategory == category) return;

    _selectedCategory = category;
    await _fetchCurrentSelection();
  }

  // Search products.
  Future<void> searchProducts(String query) async {
    _searchQuery = query.trim();
    await _fetchCurrentSelection();
  }

  // Fetch products according to the current search and category.
  Future<void> _fetchCurrentSelection() async {
    final requestId = ++_requestId;

    emit(const ProductLoading());

    await _loadCategories();
    if (requestId != _requestId) return;

    unawaited(_loadCategoryImages());

    try {
      if (_searchQuery.isNotEmpty) {
        // Search first, then filter by selected category.
        final searchResults = await _repository.searchProducts(_searchQuery);

        if (requestId != _requestId) return;

        final filteredProducts = _selectedCategory == null
            ? searchResults
            : searchResults
                  .where((product) => product.category == _selectedCategory)
                  .toList();

        if (filteredProducts.isEmpty) {
          emit(const ProductEmpty());
          return;
        }

        emit(
          ProductSuccess(
            products: filteredProducts,
            total: filteredProducts.length,
            skip: filteredProducts.length,
            hasReachedMax: true,
            categories: _categories,
            selectedCategory: _selectedCategory,
            categoryImages: _categoryImages,
          ),
        );

        return;
      }

      // Category filtering without search.
      final response = _selectedCategory == null
          ? await _repository.getProducts(limit: _pageSize, skip: 0)
          : await _repository.getProductsByCategory(
              _selectedCategory!,
              limit: _pageSize,
              skip: 0,
            );

      if (requestId != _requestId) return;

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
          categories: _categories,
          selectedCategory: _selectedCategory,
          categoryImages: _categoryImages,
        ),
      );
    } catch (e) {
      if (requestId != _requestId) return;
      emit(ProductError(_errorMessage(e)));
    }
  }

  // Load the next page.
  Future<void> loadMore() async {
    final currentState = state;

    if (currentState is! ProductSuccess) return;

    if (currentState.isLoadingMore ||
        currentState.hasReachedMax ||
        _searchQuery.isNotEmpty) {
      return;
    }

    final requestId = _requestId;

    emit(_copyWith(currentState, isLoadingMore: true));

    try {
      final response = currentState.selectedCategory == null
          ? await _repository.getProducts(
              limit: _pageSize,
              skip: currentState.skip,
            )
          : await _repository.getProductsByCategory(
              currentState.selectedCategory!,
              limit: _pageSize,
              skip: currentState.skip,
            );

      if (requestId != _requestId) return;

      final updatedProducts = [...currentState.products, ...response.products];

      final updatedSkip = currentState.skip + response.products.length;

      emit(
        ProductSuccess(
          products: updatedProducts,
          total: response.total,
          skip: updatedSkip,
          hasReachedMax:
              updatedSkip >= response.total || response.products.isEmpty,
          categories: currentState.categories,
          selectedCategory: currentState.selectedCategory,
          categoryImages: _categoryImages,
        ),
      );
    } catch (e) {
      if (requestId != _requestId) return;

      emit(
        _copyWith(
          currentState,
          isLoadingMore: false,
          paginationError: _errorMessage(e),
        ),
      );
    }
  }

  // Preserve existing state while updating pagination properties.
  ProductSuccess _copyWith(
    ProductSuccess current, {
    bool? isLoadingMore,
    String? paginationError,
    Map<String, String>? categoryImages,
  }) {
    return ProductSuccess(
      products: current.products,
      total: current.total,
      skip: current.skip,
      isLoadingMore: isLoadingMore ?? current.isLoadingMore,
      hasReachedMax: current.hasReachedMax,
      paginationError: paginationError,
      categories: current.categories,
      selectedCategory: current.selectedCategory,
      categoryImages: categoryImages ?? current.categoryImages,
    );
  }

  String _errorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
