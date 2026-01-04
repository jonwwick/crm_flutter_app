import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crm_flutter_app/features/product/repository/product_repository.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository productRepository;

  ProductBloc({required this.productRepository}) : super(ProductInitial()) {
    on<CreateProduct>(_onCreateProduct);
    on<FetchProducts>(
      _onFetchProducts,
      transformer: droppable(), // Tránh gọi API liên tục khi cuộn
    );
    on<ResetProducts>(_onResetProducts);
    on<FetchProductDetail>(_onFetchProductDetail);
    on<UpdateProduct>(_onUpdateProduct);
    on<DeleteProduct>(_onDeleteProduct);
  }

  Future<void> _onUpdateProduct(
    UpdateProduct event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductUpdateLoading());
    try {
      final updatedProduct = await productRepository.updateProduct(
        event.id,
        event.data,
      );
      emit(ProductUpdateSuccess(updatedProduct));
    } catch (e) {
      emit(ProductUpdateFailure(e.toString()));
    }
  }

  Future<void> _onDeleteProduct(
    DeleteProduct event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductDeleteLoading());
    try {
      await productRepository.deleteProduct(event.id);
      emit(ProductDeleteSuccess());
    } catch (e) {
      emit(ProductDeleteFailure(e.toString()));
    }
  }

  Future<void> _onFetchProductDetail(
    FetchProductDetail event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductDetailLoading());
    try {
      final product = await productRepository.fetchProductDetail(event.id);
      emit(ProductDetailLoadSuccess(product));
    } catch (e) {
      emit(ProductDetailLoadFailure(e.toString()));
    }
  }

  Future<void> _onResetProducts(
    ResetProducts event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductInitial());
  }

  Future<void> _onFetchProducts(
    FetchProducts event,
    Emitter<ProductState> emit,
  ) async {
    final currentState = state;

    // Nếu đã load hết và không phải refresh thì dừng
    if (currentState is ProductLoadSuccess &&
        currentState.hasReachedMax &&
        !event.isRefreshing)
      return;

    try {
      // Nếu là refresh hoặc lần tải đầu (ProductInitial) -> tải page 1
      if (event.isRefreshing || currentState is ProductInitial) {
        emit(ProductLoading());
        final result = await productRepository.fetchProducts(
          page: 1,
          searchTerm: event.searchTerm,
          inStockOnly: event.inStockOnly,
        );

        emit(
          ProductLoadSuccess(
            products: result['products'],
            totalItems: result['totalItems'],
            currentPage: result['currentPage'],
            hasReachedMax: result['currentPage'] >= result['totalPages'],
          ),
        );
        return;
      }

      // Nếu ở trạng thái đã có dữ liệu -> tải trang tiếp theo
      if (currentState is ProductLoadSuccess) {
        final nextPage = currentState.currentPage + 1;
        final result = await productRepository.fetchProducts(
          page: nextPage,
          searchTerm: event.searchTerm,
          inStockOnly: event.inStockOnly,
        );

        final newProducts = result['products'] as List<Product>;

        emit(
          newProducts.isEmpty
              ? currentState.copyWith(hasReachedMax: true)
              : ProductLoadSuccess(
                products: currentState.products + newProducts,
                totalItems: result['totalItems'],
                currentPage: result['currentPage'],
                hasReachedMax: result['currentPage'] >= result['totalPages'],
              ),
        );
      }
    } catch (e) {
      emit(ProductLoadFailure(e.toString()));
    }
  }

  Future<void> _onCreateProduct(
    CreateProduct event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductCreationLoading());
    try {
      final createProduct = await productRepository.createProduct(event.data);
      emit(ProductCreationSuccess(createProduct));
    } catch (e) {
      emit(ProductCreationFailure(e.toString()));
    }
  }
}
