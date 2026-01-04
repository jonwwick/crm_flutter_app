import 'package:crm_flutter_app/features/order/bloc/order_event.dart';
import 'package:crm_flutter_app/features/order/bloc/order_state.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:crm_flutter_app/features/order/repository/order_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository orderRepository;

  OrderBloc({required this.orderRepository}) : super(OrderInitial()) {
    on<AddContactsToOrder>((event, emit) async {
      // Dùng chung state loading update để hiển thị vòng xoay
      emit(OrderUpdateLoading(isProductUpdate: false));
      try {
        await orderRepository.addContactsToOrder(
          event.orderId,
          event.contactIds,
        );

        // Báo thành công
        emit(OrderUpdateSuccess(isProductUpdate: false));

        // QUAN TRỌNG: Tải lại chi tiết đơn hàng để danh sách Contact mới hiện ra ngay lập tức
        add(FetchOrderDetail(event.orderId));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    on<CreateOrder>((event, emit) async {
      emit(OrderLoading());
      try {
        final newOrder = await orderRepository.createOrder(event.data);
        emit(OrderSuccess(newOrder));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    // order_bloc.dart

    on<FetchOrders>((event, emit) async {
      try {
        // 1. Xác định trạng thái hiện tại
        List<Order> currentOrders = [];
        int nextPage = 1;

        // Nếu không phải là Refresh (tức là Load More) và state hiện tại là Success
        // thì ta lấy dữ liệu cũ ra để nối thêm vào
        if (!event.isRefreshing && state is OrderListSuccess) {
          final currentState = state as OrderListSuccess;

          // Nếu đã tải hết rồi thì không gọi API nữa
          if (currentState.hasReachedMax) return;

          currentOrders = currentState.orders;
          nextPage = currentState.currentPage + 1;
        } else {
          // Nếu là Refresh (kéo từ trên xuống), emit Loading và reset page về 1
          emit(OrderListLoading());
        }

        // 2. Gọi API
        final result = await orderRepository.fetchOrders(
          page: event.isRefreshing ? 1 : nextPage, // Quan trọng
          limit: event.limit,
          searchTerm: event.searchTerm,
          paymentStatus: event.paymentStatus,
          deliveryStatus: event.deliveryStatus,
          fromDate: event.fromDate,
          toDate: event.toDate,
          customerId: event.customerId,
        );

        final List<Order> newOrders = result['orders'];
        final int totalItems = result['totalItems'];
        final double totalAmount = result['totalAmount']; // Nếu backend trả về

        // 3. Kiểm tra xem đã hết dữ liệu chưa (nếu số lượng trả về < limit)
        final bool hasReachedMax =
            newOrders.isEmpty || newOrders.length < event.limit;

        // 4. Emit State mới (Nối cũ + mới)
        emit(
          OrderListSuccess(
            orders:
                event.isRefreshing ? newOrders : (currentOrders + newOrders),
            totalCount: totalItems,
            totalAmount: totalAmount,
            currentPage: event.isRefreshing ? 1 : nextPage,
            hasReachedMax: hasReachedMax,
          ),
        );
      } catch (e) {
        print('❌ [OrderBloc] Error: $e');
        emit(OrderFailure(e.toString()));
      }
    });

    on<FetchOrderDetail>((event, emit) async {
      emit(OrderDetailLoading());
      try {
        final order = await orderRepository.fetchOrderDetail(event.id);
        emit(OrderDetailSuccess(order));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    on<UpdateOrder>((event, emit) async {
      emit(OrderUpdateLoading(isProductUpdate: false));
      try {
        await orderRepository.updateOrder(event.id, event.data);

        emit(OrderUpdateSuccess(isProductUpdate: false));

        // Tự động reload lại chi tiết sau khi update thành công
        add(FetchOrderDetail(event.id));
      } catch (e) {
        emit(OrderUpdateFailure(e.toString()));
      }
    });

    on<UpdateOrderProduct>((event, emit) async {
      emit(OrderUpdateLoading(isProductUpdate: true)); // ✅ Thêm flag
      try {
        await orderRepository.updateOrderProduct(
          event.orderId,
          event.productId,
          event.data,
        );
        emit(OrderUpdateSuccess(isProductUpdate: true));
        add(FetchOrderDetail(event.orderId));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    on<AddProductToOrder>((event, emit) async {
      emit(OrderUpdateLoading(isProductUpdate: true)); // ✅ Thêm flag
      try {
        await orderRepository.addProductToOrder(event.orderId, event.data);
        emit(OrderUpdateSuccess(isProductUpdate: true));
        add(FetchOrderDetail(event.orderId));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    on<RemoveOrderProduct>((event, emit) async {
      emit(OrderUpdateLoading(isProductUpdate: true)); // ✅ Thêm flag
      try {
        await orderRepository.removeOrderProduct(
          event.orderId,
          event.junctionId,
        );
        emit(OrderUpdateSuccess(isProductUpdate: true));
        add(FetchOrderDetail(event.orderId));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    on<AddListProductsToOrder>((event, emit) async {
      emit(
        OrderUpdateLoading(isProductUpdate: true),
      ); // Dùng chung state loading của update
      try {
        await orderRepository.addListProductsToOrder(
          event.orderId,
          event.productsData,
        );

        emit(OrderUpdateSuccess(isProductUpdate: true));
        add(FetchOrderDetail(event.orderId)); // Tự động tải lại dữ liệu
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });
    on<DeleteOrder>((event, emit) async {
      emit(OrderDeleteLoading());
      try {
        await orderRepository.deleteOrder(event.id);
        emit(OrderDeleteSuccess());
      } catch (e) {
        emit(OrderDeleteFailure(e.toString()));
      }
    });

    on<ApproveOrder>((event, emit) async {
      try {
        await orderRepository.approveOrder(
          event.orderId,
          event.status,
          note: event.note,
        );

        emit(OrderUpdateSuccess(isProductUpdate: false));

        add(FetchOrderDetail(event.orderId));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });

    // Trong OrderBloc (thêm vào constructor)
    on<RequestApproval>((event, emit) async {
      // Có thể dùng chung state loading hoặc tạo state riêng
      emit(OrderUpdateLoading());
      try {
        await orderRepository.requestApproval(event.orderId);

        // Emit success chung để đóng dialog hoặc hiển thị snackbar
        emit(OrderUpdateSuccess(isProductUpdate: false));

        // Reload lại đơn hàng để cập nhật trạng thái mới (Pending) lên UI
        add(FetchOrderDetail(event.orderId));
      } catch (e) {
        emit(OrderFailure(e.toString()));
      }
    });
  }
}
