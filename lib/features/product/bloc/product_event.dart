import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => [];
}

class CreateProduct extends ProductEvent {
  final Map<String, dynamic> data;
  const CreateProduct(this.data);
  @override
  List<Object> get props => [data];
}

class FetchProducts extends ProductEvent {
  final int? page;
  final String? searchTerm;
  final bool isRefreshing;
  final bool? inStockOnly;
  const FetchProducts({
    this.page,
    this.searchTerm,
    this.isRefreshing = false,
    this.inStockOnly,
  });

  @override
  List<Object?> get props => [page, searchTerm, isRefreshing, inStockOnly];
}

class ResetProducts extends ProductEvent {}

class FetchProductDetail extends ProductEvent {
  final int id;
  const FetchProductDetail(this.id);
  @override
  List<Object> get props => [id];
}

class UpdateProduct extends ProductEvent {
  final int id;
  final Map<String, dynamic> data;
  const UpdateProduct(this.id, this.data);
  @override
  List<Object> get props => [id, data];
}

class DeleteProduct extends ProductEvent {
  final int id;
  const DeleteProduct(this.id);
  @override
  List<Object> get props => [id];
}
