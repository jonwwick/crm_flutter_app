import 'dart:convert';

import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/features/activity/model/activity_model.dart';
import 'package:http/http.dart' as http;

class ActivityRepository {
  final AuthRepository authRepository;
  final String _baseUrl = 'http://192.168.1.17:8000/api';

  ActivityRepository({required this.authRepository});

  Future<void> deleteActivity(int id) async {
    final token = await authRepository.getToken();
    final response = await http.delete(
      Uri.parse('$_baseUrl/activities/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete activity');
    }
  }

  Future<Activity> fetchActivityDetail(int activityId) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final uri = Uri.parse('$_baseUrl/activities/$activityId');
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return Activity.fromJson(json.decode(response.body));
    } else {
      throw Exception('Tải chi tiết hoạt động thất bại');
    }
  }

  Future<Activity> updateActivity(
    int activityId, // Chỉ cần ID của hoạt động
    Map<String, dynamic> data,
  ) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    // API Route: /api/activities/456 (với 456 là activityId)
    final uri = Uri.parse('$_baseUrl/activities/$activityId');

    final response = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(data),
    );

    if (response.statusCode == 200) {
      return Activity.fromJson(json.decode(response.body));
    } else {
      final errorData = json.decode(response.body);
      throw Exception('Cập nhật hoạt động thất bại: ${errorData['message']}');
    }
  }

  Future<List<Activity>> getActivities({
    int? customerId,
    int? leadId,
    int? opportunityId,
    int? contactId,
    int? orderId,
    String? type,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    // Xây dựng query parameters
    final queryParams = {
      if (customerId != null) 'customerId': customerId.toString(),
      if (leadId != null) 'leadId': leadId.toString(),
      if (opportunityId != null) 'opportunityId': opportunityId.toString(),
      if (contactId != null) 'contactId': contactId.toString(),
      if (orderId != null) 'orderId': orderId.toString(),
      if (type != null) 'type': type,
      if (fromDate != null) 'fromDate': fromDate.toIso8601String(),
      if (toDate != null) 'toDate': toDate.toIso8601String(),
    };

    final uri = Uri.parse(
      '$_baseUrl/activities',
    ).replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => Activity.fromJson(item)).toList();
    } else {
      throw Exception('Tải danh sách hoạt động thất bại');
    }
  }

  // --- HÀM CREATEACTIVITY ĐÃ SỬA LẠI ---
  Future<Activity> createActivity(Map<String, dynamic> data) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    // API giờ là /api/activities (không còn lồng nhau)
    final uri = Uri.parse('$_baseUrl/activities');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(data),
    );

    if (response.statusCode == 201) {
      return Activity.fromJson(json.decode(response.body));
    } else {
      final errorData = json.decode(response.body);
      throw Exception('Tạo hoạt động thất bại: ${errorData['message']}');
    }
  }
}
