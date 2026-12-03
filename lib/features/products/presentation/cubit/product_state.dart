import 'package:equatable/equatable.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {
  const ProductInitial();
}

class ProductLoading extends ProductState {
  const ProductLoading();
}

class ProductSuccess extends ProductState {
  final List<ProductModel> products;
  final int total;
  final int skip;
  final bool isLoadingMore;
  final bool hasReachedMax;
  final String? paginationError;
  final List<String> categories;
  final String? selectedCategory;
  final Map<String, String> categoryImages;

  const ProductSuccess({
    required this.products,
    required this.total,
    required this.skip,
    this.isLoadingMore = false,
    this.hasReachedMax = false,
    this.paginationError,
    this.categories = const [],
    this.selectedCategory,
    this.categoryImages = const {},
  });

  @override
  List<Object?> get props => [
    products,
    total,
    skip,
    isLoadingMore,
    hasReachedMax,
    paginationError,
    categories,
    selectedCategory,
    categoryImages,
  ];
}

class ProductEmpty extends ProductState {
  const ProductEmpty();
}

class ProductError extends ProductState {
  final String message;

  const ProductError(this.message);

  @override
  List<Object?> get props => [message];
}
