import 'package:crm_flutter_app/auth/model/user_model.dart';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart'; // Hoặc đường dẫn tới User model của bạn

class ApprovalHistoryItem {
  final int id;
  final String action; // 'Gửi yêu cầu', 'Phê duyệt', 'Từ chối'
  final String? note;
  final DateTime createdAt;
  final UserModel? user; // Người thực hiện

  ApprovalHistoryItem({
    required this.id,
    required this.action,
    this.note,
    required this.createdAt,
    this.user,
  });

  factory ApprovalHistoryItem.fromJson(Map<String, dynamic> json) {
    return ApprovalHistoryItem(
      id: json['id'],
      action: json['action'] ?? '',
      note: json['note'],
      createdAt: DateTime.parse(json['createdAt']),
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }
}
