import 'package:equatable/equatable.dart';

abstract class OrderEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class CreateOrder extends OrderEvent {
  final Map<String, dynamic> data;
  CreateOrder(this.data);
}

class FetchOrders extends OrderEvent {
  final String? searchTerm;
  final bool isRefreshing;
  final String? paymentStatus;
  final String? deliveryStatus;
  final DateTime? fromDate;
  final DateTime? toDate;
  final int? customerId;
  final int page; // Thêm page
  final int limit;

  FetchOrders({
    this.searchTerm,
    this.isRefreshing = false,
    this.paymentStatus,
    this.deliveryStatus,
    this.fromDate,
    this.toDate,
    this.customerId,
    this.page = 1, // Mặc định trang 1
    this.limit = 20, // Mặc định 20 item
  });

  @override
  List<Object?> get props => [
    searchTerm,
    isRefreshing,
    paymentStatus,
    deliveryStatus,
    fromDate,
    toDate,
    customerId,
  ];
}

class FetchOrderDetail extends OrderEvent {
  final int id;
  FetchOrderDetail(this.id);
  @override
  List<Object> get props => [id];
}

class UpdateOrder extends OrderEvent {
  final int id;
  final Map<String, dynamic> data;
  UpdateOrder(this.id, this.data);

  @override
  List<Object> get props => [id, data];
}

class UpdateOrderProduct extends OrderEvent {
  final int orderId;
  final int productId;
  final Map<String, dynamic> data;
  UpdateOrderProduct(this.orderId, this.productId, this.data);
  @override
  List<Object> get props => [orderId, productId, data];
}

class AddProductToOrder extends OrderEvent {
  final int orderId;
  final Map<String, dynamic> data;
  AddProductToOrder(this.orderId, this.data);
  @override
  List<Object> get props => [orderId, data];
}

class RemoveOrderProduct extends OrderEvent {
  final int orderId;
  final int junctionId; // ID của dòng trong bảng nối
  RemoveOrderProduct(this.orderId, this.junctionId);
  @override
  List<Object> get props => [orderId, junctionId];
}

class AddListProductsToOrder extends OrderEvent {
  final int orderId;
  final List<Map<String, dynamic>> productsData;

  AddListProductsToOrder(this.orderId, this.productsData);

  @override
  List<Object> get props => [orderId, productsData];
}

class DeleteOrder extends OrderEvent {
  final int id;
  DeleteOrder(this.id);
  @override
  List<Object> get props => [id];
}

class ApproveOrder extends OrderEvent {
  final int orderId;
  final String status;
  final String? note;

  ApproveOrder(this.orderId, this.status, {this.note});

  @override
  List<Object?> get props => [orderId, status, note];
}

class RequestApproval extends OrderEvent {
  final int orderId;
  RequestApproval(this.orderId);

  @override
  List<Object> get props => [orderId];
}

// Thêm class này vào file order_event.dart
class AddContactsToOrder extends OrderEvent {
  final int orderId;
  final List<int> contactIds;

  AddContactsToOrder({required this.orderId, required this.contactIds});

  @override
  List<Object> get props => [orderId, contactIds];
}
