import 'package:crm_flutter_app/auth/model/user_model.dart';
import 'package:crm_flutter_app/features/activity/view/add_activity_screen.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:equatable/equatable.dart';

// Enum để quản lý loại hoạt động (giữ nguyên)
enum ActivityType { call, task, meeting, email, unknown }

class Activity extends Equatable {
  final int id;
  final ActivityType type;
  final String title;
  final String? description;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? deadline; // Cho Task
  final String? status;
  final String? result;

  // --- THÊM CÁC TRƯỜNG MỚI (TỪ HÌNH ẢNH VÀ BACKEND) ---
  final String? priority; // Mức độ ưu tiên
  final String? taskType; // Loại nhiệm vụ

  final String? phoneNumber;
  final String? callResult;
  final String? callType;
  final String? audioUrl;
  final int duration;
  final String? location;
  final bool? isAllDay;

  // --- THÊM CÁC KHÓA NGOẠI MỚI ---
  final int userId; // ID Người tạo
  final int? assigneeId; // ID Người thực hiện
  final int? customerId;
  final int? leadId;
  final int? opportunityId;
  final int? contactId; // ID Người liên quan
  final int? orderId;

  // --- THÊM CÁC OBJECT LIÊN KẾT (TỪ API INCLUDE) ---
  final User? creator; // Người tạo (từ userId)
  final UserModel? assignee; // Người thực hiện (từ assigneeId)
  final Customer? customer;
  final Lead? lead;
  final Opportunity? opportunity;
  final Contact? contact; // Người liên quan
  final Order? order;

  const Activity({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    this.startDate,
    this.endDate,
    this.status,
    this.result,
    required this.userId,
    // Thêm các trường mới vào constructor
    this.priority,
    this.taskType,
    this.assigneeId,
    this.customerId,
    this.leadId,
    this.opportunityId,
    this.contactId,
    this.orderId,
    this.creator,
    this.assignee,
    this.customer,
    this.lead,
    this.opportunity,
    this.contact,
    this.order,
    this.audioUrl,
    this.callResult,
    this.callType,
    this.deadline,
    this.isAllDay,
    this.location,
    this.phoneNumber,
    this.duration = 0,
  });

  @override
  List<Object?> get props => [
    id, title, status, type, startDate, endDate, priority, orderId,
    // Thêm các trường mới vào props
    assigneeId, customerId, leadId, opportunityId, contactId, order,
  ];

  factory Activity.fromJson(Map<String, dynamic> json) {
    // Hàm helper để parse Enum an toàn
    ActivityType _parseActivityType(String? typeStr) {
      if (typeStr == null) return ActivityType.unknown;
      try {
        return ActivityType.values.firstWhere((e) => e.name == typeStr);
      } catch (e) {
        return ActivityType.unknown;
      }
    }

    // Hàm helper parse ngày tháng an toàn
    DateTime? _parseDateTime(dynamic value) {
      if (value == null) return null;
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    return Activity(
      id: json['id'] as int,
      type: _parseActivityType(json['type']),
      title: json['title'] as String,
      description: json['description'] as String?,
      startDate: _parseDateTime(json['start_date']),
      endDate: _parseDateTime(json['end_date']),
      deadline:
          json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
      status: json['status'] as String?,
      result: json['result'] as String?,
      userId: json['userId'] as int,

      // --- PARSE CÁC TRƯỜNG MỚI ---
      priority: json['priority'] as String?,
      taskType: json['taskType'] as String?,

      phoneNumber: json['phone_number'],
      callResult: json['call_result'],
      callType: json['call_type'],
      audioUrl: json['audio_url'],
      duration: json['duration'] ?? 0,

      location: json['location'],
      isAllDay: json['is_all_day'],

      // Parse các ID
      assigneeId: json['assigneeId'] as int?,
      customerId: json['customerId'] as int?,
      leadId: json['leadId'] as int?,
      opportunityId: json['opportunityId'] as int?,
      contactId: json['contactId'] as int?,
      orderId: json['orderId'] as int?,

      // Parse các object lồng nhau (từ API include)
      creator: json['creator'] != null ? User.fromJson(json['creator']) : null,
      assignee:
          json['assignee'] != null
              ? UserModel.fromJson(json['assignee'])
              : null,
      customer:
          json['customer'] != null ? Customer.fromJson(json['customer']) : null,
      lead: json['lead'] != null ? Lead.fromJson(json['lead']) : null,
      opportunity:
          json['opportunity'] != null
              ? Opportunity.fromJson(json['opportunity'])
              : null,
      contact:
          json['contact'] != null ? Contact.fromJson(json['contact']) : null,
      order: json['order'] != null ? Order.fromJson(json['order']) : null,
    );
  }

  String get formattedDuration {
    // Nếu duration trong DB > 0 thì dùng nó
    if (duration > 0) {
      return _formatSeconds(duration);
    }

    // Fallback: Nếu DB chưa có (cũ) hoặc = 0, thử tự tính bằng startDate/endDate
    if (startDate != null && endDate != null) {
      int calculatedSeconds = endDate!.difference(startDate!).inSeconds;
      return _formatSeconds(calculatedSeconds);
    }

    return "00:00";
  }

  // Hàm helper private để format số giây thành HH:mm hoặc mm:ss
  String _formatSeconds(int seconds) {
    Duration d = Duration(seconds: seconds);
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    // Format: Giờ:Phút (Giống yêu cầu cũ của bạn)
    return "${twoDigits(d.inHours)}:$twoDigitMinutes";
  }
}
