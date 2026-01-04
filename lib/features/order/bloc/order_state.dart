import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:equatable/equatable.dart';

abstract class OrderState extends Equatable {
  @override
  List<Object> get props => [];
}

class OrderInitial extends OrderState {}

class OrderLoading extends OrderState {}

class OrderSuccess extends OrderState {
  final Order newOrder;
  OrderSuccess(this.newOrder);
  @override
  List<Object> get props => [newOrder];
}

class OrderFailure extends OrderState {
  final String error;
  OrderFailure(this.error);
}

class OrderListLoading extends OrderState {}

class OrderListSuccess extends OrderState {
  final List<Order> orders;
  final int totalCount;
  final double totalAmount;
  final bool hasReachedMax;
  final int currentPage;

  OrderListSuccess({
    required this.orders,
    required this.totalCount,
    required this.totalAmount,
    this.hasReachedMax = false,
    this.currentPage = 1,
  });
  @override
  List<Object> get props => [orders, totalCount, totalAmount];

  OrderListSuccess copyWith({
    List<Order>? orders,
    int? totalCount,
    double? totalAmount,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return OrderListSuccess(
      orders: orders ?? this.orders,
      totalCount: totalCount ?? this.totalCount,
      totalAmount: totalAmount ?? this.totalAmount,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

class OrderDetailLoading extends OrderState {}

class OrderDetailSuccess extends OrderState {
  final Order order;
  OrderDetailSuccess(this.order);
  @override
  List<Object> get props => [order];
}

class OrderDetailFailure extends OrderState {
  final String error;
  OrderDetailFailure(this.error);
  @override
  List<Object> get props => [error];
}

class OrderUpdateLoading extends OrderState {
  final bool isProductUpdate;

  OrderUpdateLoading({this.isProductUpdate = false});

  @override
  List<Object> get props => [isProductUpdate];
}

class OrderUpdateSuccess extends OrderState {
  final bool isProductUpdate;

  OrderUpdateSuccess({this.isProductUpdate = false});

  @override
  List<Object> get props => [isProductUpdate];
}

class OrderUpdateFailure extends OrderState {
  final String error;
  OrderUpdateFailure(this.error);
  @override
  List<Object> get props => [error];
}

class OrderProductUpdateSuccess extends OrderState {
  @override
  List<Object> get props => [];
}

class OrderDeleteLoading extends OrderState {}

class OrderDeleteSuccess extends OrderState {}

class OrderDeleteFailure extends OrderState {
  final String error;
  OrderDeleteFailure(this.error);
  @override
  List<Object> get props => [error];
}
