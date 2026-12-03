import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  final ProductRepository _repository;

  ProductDetailsCubit(this._repository) : super(const ProductDetailsInitial());

  int? _currentProductid;

  Future<void> loadProduct(int id) async {
    _currentProductid = id;

    emit(const ProductDetailsLoading());

    try {
      final product = await _repository.getProductById(id);

      // Ignore an outdated request if another product was selected

      if (_currentProductid != id) return;

      emit(ProductDetailsSuccess(product));
    } catch (e) {
      if (_currentProductid != id) return;

      emit(ProductDetailsError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  Future<void> retry() async {
    final id = _currentProductid;

    if (id != null) {
      await loadProduct(id);
    }
  }
}
