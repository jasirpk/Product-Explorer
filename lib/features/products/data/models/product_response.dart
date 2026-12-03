
import 'package:equatable/equatable.dart';
import 'product_model.dart';

class ProductResponse extends Equatable {
  final List<ProductModel> products;
  final int total;
  final int skip;
  final int limit;

  const ProductResponse({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      products: (json['products'] as List<dynamic>? ?? [])
          .map(
            (product) => ProductModel.fromJson(
          product as Map<String, dynamic>,
        ),
      )
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    products,
    total,
    skip,
    limit,
  ];
}
