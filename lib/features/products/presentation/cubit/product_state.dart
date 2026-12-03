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

  const ProductSuccess({
    required this.products,
    required this.total,
    required this.skip,
    this.isLoadingMore = false,
    this.hasReachedMax = false,
    this.paginationError,
  });

  @override
  List<Object?> get props => [
    products,
    total,
    skip,
    isLoadingMore,
    hasReachedMax,
    paginationError,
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
