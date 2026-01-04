import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:equatable/equatable.dart';

abstract class ProductState extends Equatable {
  const ProductState();
  @override
  List<Object> get props => [];
}

class ProductInitial extends ProductState {}

class ProductCreationLoading extends ProductState {}

class ProductCreationSuccess extends ProductState {
  final Product product;
  const ProductCreationSuccess(this.product);
  @override
  List<Object> get props => [product];
}

class ProductCreationFailure extends ProductState {
  final String error;
  const ProductCreationFailure(this.error);
  @override
  List<Object> get props => [error];
}

class ProductLoading extends ProductState {}

class ProductLoadSuccess extends ProductState {
  final List<Product> products;
  final bool hasReachedMax;
  final int totalItems;
  final int currentPage;

  const ProductLoadSuccess({
    this.products = const [],
    this.hasReachedMax = false,
    this.totalItems = 0,
    this.currentPage = 1,
  });

  ProductLoadSuccess copyWith({
    List<Product>? products,
    bool? hasReachedMax,
    int? totalItems,
    int? currentPage,
  }) {
    return ProductLoadSuccess(
      products: products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      totalItems: totalItems ?? this.totalItems,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object> get props => [products, hasReachedMax, totalItems, currentPage];
}

class ProductLoadFailure extends ProductState {
  final String error;
  const ProductLoadFailure(this.error);
  @override
  List<Object> get props => [error];
}

class ProductDetailLoading extends ProductState {}

class ProductDetailLoadSuccess extends ProductState {
  final Product product;
  const ProductDetailLoadSuccess(this.product);
  @override
  List<Object> get props => [product];
}

class ProductDetailLoadFailure extends ProductState {
  final String error;
  const ProductDetailLoadFailure(this.error);
  @override
  List<Object> get props => [error];
}

class ProductUpdateLoading extends ProductState {}

class ProductUpdateSuccess extends ProductState {
  final Product product; // Trả về data mới
  const ProductUpdateSuccess(this.product);
  @override
  List<Object> get props => [product];
}

class ProductUpdateFailure extends ProductState {
  final String error;
  const ProductUpdateFailure(this.error);
  @override
  List<Object> get props => [error];
}

// --- STATE MỚI CHO XÓA ---
class ProductDeleteLoading extends ProductState {}

class ProductDeleteSuccess extends ProductState {}

class ProductDeleteFailure extends ProductState {
  final String error;
  const ProductDeleteFailure(this.error);
  @override
  List<Object> get props => [error];
}
