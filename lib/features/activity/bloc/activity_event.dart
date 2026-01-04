import 'package:equatable/equatable.dart';

abstract class ActivityEvent extends Equatable {
  const ActivityEvent();
  @override
  List<Object?> get props => [];
}

class FetchActivities extends ActivityEvent {
  final int? customerId;
  final int? leadId;
  final int? opportunityId;
  final String? type;
  final int? contactId;
  final int? orderId;
  final String? searchTerm;
  final DateTime? fromDate;
  final DateTime? toDate;

  const FetchActivities({
    this.customerId,
    this.leadId,
    this.opportunityId,
    this.contactId,
    this.orderId,
    this.type,
    this.searchTerm,
    this.fromDate,
    this.toDate,
  });

  @override
  List<Object?> get props => [
    customerId,
    leadId,
    opportunityId,
    contactId,
    orderId,
    type,
    searchTerm,
    fromDate,
    toDate,
  ];
}

// --- Sửa lại AddActivity Event ---
class AddActivity extends ActivityEvent {
  final Map<String, dynamic> data; // Chỉ cần data

  const AddActivity(this.data);

  @override
  List<Object> get props => [data];
}

class UpdateActivity extends ActivityEvent {
  final int activityId; // ID của hoạt động cần cập nhật
  final Map<String, dynamic> data; // Dữ liệu mới

  // Thêm các trường context để BLoC biết cần tải lại danh sách nào
  final int? customerId;
  final int? leadId;
  final int? contactId;
  final int? opportunityId;
  final int? orderId;

  const UpdateActivity({
    required this.activityId,
    required this.data,
    this.customerId, // Cung cấp ID của Customer đang xem
    this.leadId, // Hoặc ID của Lead đang xem
    this.contactId,
    this.orderId,
    this.opportunityId,
  });

  @override
  List<Object?> get props => [
    activityId,
    data,
    customerId,
    leadId,
    contactId,
    orderId,
    opportunityId,
  ];
}

class FetchActivityDetail extends ActivityEvent {
  final int activityId;
  const FetchActivityDetail(this.activityId);
  @override
  List<Object> get props => [activityId];
}

class DeleteActivity extends ActivityEvent {
  final int activityId;
  final int? relatedEntityId; // ID của Customer/Opportunity để reload lại list
  final String
  entityType; // 'customer' hoặc 'opportunity' để biết reload cái nào

  const DeleteActivity({
    required this.activityId,
    this.relatedEntityId,
    this.entityType = 'opportunity', // Mặc định
  });

  @override
  List<Object> get props => [activityId];
}
