import 'package:equatable/equatable.dart';

abstract class CustomerEvent extends Equatable {
  const CustomerEvent();
  @override
  List<Object?> get props => [];
}

class CreateCustomer extends CustomerEvent {
  final Map<String, dynamic> customerData;
  const CreateCustomer(this.customerData);
  @override
  List<Object> get props => [customerData];
}

class FetchSectors extends CustomerEvent {}

class FetchIndustries extends CustomerEvent {
  final int sectorId;

  const FetchIndustries(this.sectorId);

  @override
  List<Object> get props => [sectorId];
}

class FetchCustomers extends CustomerEvent {
  final String? searchTerm;
  final bool isRefreshing; // Cờ báo làm mới (tải lại trang 1)
  final bool hasOrders;
  final DateTime? fromDate;
  final DateTime? toDate;

  const FetchCustomers({
    this.searchTerm,
    this.isRefreshing = false,
    this.hasOrders = false,
    this.fromDate,
    this.toDate,
  });

  @override
  List<Object?> get props => [
    searchTerm,
    isRefreshing,
    fromDate,
    toDate,
    hasOrders,
  ];
}

class ResetCustomers extends CustomerEvent {
  const ResetCustomers();

  @override
  List<Object> get props => [];
}

class UpdateCustomer extends CustomerEvent {
  final int customerId;
  final Map<String, dynamic> customerData;
  const UpdateCustomer(this.customerId, this.customerData);
  @override
  List<Object> get props => [customerId, customerData];
}

class DeleteCustomer extends CustomerEvent {
  final int customerId;
  const DeleteCustomer(this.customerId);
  @override
  List<Object> get props => [customerId];
}

class FetchCustomerDetail extends CustomerEvent {
  final int id;
  const FetchCustomerDetail(this.id);
  @override
  List<Object> get props => [id];
}

class LinkContactsToCustomer extends CustomerEvent {
  final int customerId;
  final List<int> contactIds;
  const LinkContactsToCustomer({
    required this.customerId,
    required this.contactIds,
  });

  @override
  List<Object> get props => [customerId, contactIds];
}

class LinkOpportunitiesToCustomer extends CustomerEvent {
  final int customerId;
  final List<int> opportunityIds;
  const LinkOpportunitiesToCustomer({
    required this.customerId,
    required this.opportunityIds,
  });
}

class LinkOrdersToCustomer extends CustomerEvent {
  final int customerId;
  final List<int> orderIds;
  const LinkOrdersToCustomer({
    required this.customerId,
    required this.orderIds,
  });

  @override
  List<Object> get props => [customerId, orderIds];
}

class UnlinkOrderFromCustomer extends CustomerEvent {
  final int orderId;
  // Cần customerId để reload lại data sau khi gỡ
  final int customerId;

  const UnlinkOrderFromCustomer({
    required this.orderId,
    required this.customerId,
  });
  @override
  List<Object> get props => [orderId, customerId];
}

// Sự kiện gỡ cơ hội bán hàng khỏi khách hàng
class UnlinkOpportunityFromCustomer extends CustomerEvent {
  final int opportunityId;
  final int customerId;

  const UnlinkOpportunityFromCustomer({
    required this.opportunityId,
    required this.customerId,
  });
  @override
  List<Object> get props => [opportunityId, customerId];
}

class UnlinkContactFromCustomer extends CustomerEvent {
  final int contactId;
  final int customerId;

  const UnlinkContactFromCustomer({
    required this.contactId,
    required this.customerId,
  });
  @override
  List<Object> get props => [contactId, customerId];
}
