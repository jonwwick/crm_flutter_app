import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class ContactEvent extends Equatable {
  const ContactEvent();
  @override
  List<Object?> get props => [];
}

// Sự kiện tải danh sách liên hệ (có tìm kiếm)
class FetchContacts extends ContactEvent {
  final int page;
  final int limit;
  final String? searchTerm;
  // Bạn có thể thêm filters nếu muốn
  // final Map<String, dynamic>? filters;

  const FetchContacts({
    this.page = 1,
    this.limit = 20,
    this.searchTerm,
    // this.filters,
  });

  @override
  List<Object?> get props => [page, limit, searchTerm];
}

// Sự kiện tải chi tiết một liên hệ
class FetchContactDetail extends ContactEvent {
  final int id;
  const FetchContactDetail(this.id);
  @override
  List<Object> get props => [id];
}

// Sự kiện tạo liên hệ mới
class CreateContact extends ContactEvent {
  final Map<String, dynamic> data;
  const CreateContact(this.data);
  @override
  List<Object> get props => [data];
}

// Sự kiện cập nhật liên hệ
class UpdateContact extends ContactEvent {
  final int id;
  final Map<String, dynamic> data;
  const UpdateContact(this.id, this.data);
  @override
  List<Object> get props => [id, data];
}

// Sự kiện xóa liên hệ
class DeleteContact extends ContactEvent {
  final int id;
  const DeleteContact(this.id);
  @override
  List<Object> get props => [id];
}

// --- Các sự kiện Import (Tương tự Lead) ---
class PreviewImportContacts extends ContactEvent {
  final File file;
  const PreviewImportContacts(this.file);
  @override
  List<Object> get props => [file];
}

class ConfirmImportContacts extends ContactEvent {
  final File file;
  final Map<String, String> columnMapping;
  const ConfirmImportContacts(this.file, this.columnMapping);
  @override
  List<Object> get props => [file, columnMapping];
}

class UpdateContactRoles extends ContactEvent {
  final int customerId; // ID của Customer để biết reload ai
  final int contactId;
  final List<String> roles;

  const UpdateContactRoles(this.customerId, this.contactId, this.roles);

  @override
  List<Object> get props => [customerId, contactId, roles];
}

class LinkOrdersToContact extends ContactEvent {
  final int contactId;
  final List<int> orderIds;
  const LinkOrdersToContact({required this.contactId, required this.orderIds});
}

class LinkOpportunitiesToContact extends ContactEvent {
  final int contactId;
  final List<int> opportunityIds;
  const LinkOpportunitiesToContact({
    required this.contactId,
    required this.opportunityIds,
  });
}

// Sự kiện gỡ đơn hàng khỏi liên hệ
class UnlinkOrderFromContact extends ContactEvent {
  final int orderId;
  final int contactId; // Để reload lại data

  const UnlinkOrderFromContact({
    required this.orderId,
    required this.contactId,
  });
  @override
  List<Object> get props => [orderId, contactId];
}

// Sự kiện gỡ cơ hội bán hàng khỏi liên hệ
class UnlinkOpportunityFromContact extends ContactEvent {
  final int opportunityId;
  final int contactId;

  const UnlinkOpportunityFromContact({
    required this.opportunityId,
    required this.contactId,
  });
  @override
  List<Object> get props => [opportunityId, contactId];
}
