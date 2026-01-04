import 'package:equatable/equatable.dart';

abstract class OpportunityEvent extends Equatable {
  const OpportunityEvent();
  @override
  List<Object?> get props => [];
}

class CreateOpportunity extends OpportunityEvent {
  final Map<String, dynamic> opportunityData;
  const CreateOpportunity(this.opportunityData);
  @override
  List<Object> get props => [opportunityData];
}

class FetchOpportunities extends OpportunityEvent {
  final String? searchTerm;
  final bool isRefreshing;
  final int? customerId; // Lọc cơ hội của khách hàng cụ thể
  final int? leadId; // Lọc cơ hội từ tiềm năng cụ thể
  final DateTime? fromDate; // Lọc theo ngày bắt đầu
  final DateTime? toDate; // Lọc theo ngày kết thúc
  final String? stage;
  const FetchOpportunities({
    this.searchTerm,
    this.isRefreshing = false,
    this.customerId,
    this.leadId,
    this.fromDate,
    this.toDate,
    this.stage,
  });

  @override
  List<Object?> get props => [
    searchTerm,
    isRefreshing,
    customerId,
    leadId,
    fromDate,
    toDate,
    stage,
  ];
}

class FetchOpportunityDetail extends OpportunityEvent {
  final int id;
  const FetchOpportunityDetail(this.id);
  @override
  List<Object> get props => [id];
}

class UpdateOpportunity extends OpportunityEvent {
  final int id;
  final Map<String, dynamic> data;
  const UpdateOpportunity(this.id, this.data);
  @override
  List<Object> get props => [id, data];
}

class AddProductToOpportunity extends OpportunityEvent {
  final int opportunityId;
  final Map<String, dynamic>
  data; // { "productId": 1, "quantity": 2, "unitPrice": 100000 }

  const AddProductToOpportunity(this.opportunityId, this.data);

  @override
  List<Object> get props => [opportunityId, data];
}

class UpdateProductInOpportunity extends OpportunityEvent {
  final int opportunityId;
  final int productId;
  final Map<String, dynamic> data;

  const UpdateProductInOpportunity(
    this.opportunityId,
    this.productId,
    this.data,
  );
  @override
  List<Object> get props => [opportunityId, productId, data];
}

class RemoveProductFromOpportunity extends OpportunityEvent {
  final int opportunityId;
  final int junctionId; // ID của bảng nối (OpportunityProduct)

  const RemoveProductFromOpportunity(this.opportunityId, this.junctionId);
  @override
  List<Object> get props => [opportunityId, junctionId];
}

class AddListProductsToOpportunity extends OpportunityEvent {
  final int opportunityId;
  final List<Map<String, dynamic>> productsData; // Nhận một danh sách

  const AddListProductsToOpportunity(this.opportunityId, this.productsData);

  @override
  List<Object> get props => [opportunityId, productsData];
}

class DeleteOpportunity extends OpportunityEvent {
  final int id;
  const DeleteOpportunity(this.id);

  @override
  List<Object> get props => [id];
}

class LinkOrdersToOpportunity extends OpportunityEvent {
  final int opportunityId;
  final List<int> orderIds;
  const LinkOrdersToOpportunity({
    required this.opportunityId,
    required this.orderIds,
  });
}

class LinkContactsToOpportunity extends OpportunityEvent {
  final int opportunityId;
  final List<int> contactIds;
  const LinkContactsToOpportunity({
    required this.opportunityId,
    required this.contactIds,
  });
}

// Sự kiện gỡ đơn hàng khỏi cơ hội
class UnlinkOrderFromOpportunity extends OpportunityEvent {
  final int orderId;
  final int opportunityId; // Để reload lại data

  const UnlinkOrderFromOpportunity({
    required this.orderId,
    required this.opportunityId,
  });
  @override
  List<Object> get props => [orderId, opportunityId];
}

// Sự kiện gỡ liên hệ khỏi cơ hội
class UnlinkContactFromOpportunity extends OpportunityEvent {
  final int contactId;
  final int opportunityId;

  const UnlinkContactFromOpportunity({
    required this.contactId,
    required this.opportunityId,
  });
  @override
  List<Object> get props => [contactId, opportunityId];
}
