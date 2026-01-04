import 'dart:convert';

import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';
import 'package:crm_flutter_app/features/opportunity/model/opportunity_stage_group_model.dart';
import 'package:http/http.dart' as http;

class OpportunityRepository {
  final AuthRepository authRepository;
  final String _baseUrl =
      'http://192.168.1.17:8000/api'; // Đảm bảo IP/port đúng

  const OpportunityRepository({required this.authRepository});

  Future<void> unlinkOrder(int orderId) async {
    final token = await authRepository.getToken();
    // Gọi API set opportunityId của Order về null
    final uri = Uri.parse('$_baseUrl/orders/$orderId/unlink-opportunity');

    final response = await http.patch(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) throw Exception('Lỗi gỡ đơn hàng');
  }

  // Gỡ liên hệ (Xóa khỏi bảng trung gian)
  Future<void> unlinkContact(int oppId, int contactId) async {
    final token = await authRepository.getToken();
    // Gọi API xóa liên kết trong bảng trung gian
    final uri = Uri.parse('$_baseUrl/opportunities/$oppId/unlink-contact');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'contactId': contactId}),
    );

    if (response.statusCode != 200) throw Exception('Lỗi gỡ liên hệ');
  }

  Future<void> deleteOpportunity(int id) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final response = await http.delete(
      Uri.parse('$_baseUrl/opportunities/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Xóa thất bại: ${response.body}');
    }
  }

  Future<Opportunity> updateProductInOpportunity(
    int opportunityId,
    int productId,
    Map<String, dynamic> data,
  ) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final uri = Uri.parse(
      '$_baseUrl/opportunities/$opportunityId/products/$productId',
    );

    final response = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(data),
    );

    if (response.statusCode == 200) {
      return Opportunity.fromJson(json.decode(response.body));
    } else {
      final errorData = json.decode(response.body);
      throw Exception('Cập nhật hàng hóa thất bại: ${errorData['message']}');
    }
  }

  // --- HÀM MỚI: XÓA HÀNG HÓA ---
  Future<Opportunity> removeProductFromOpportunity(
    int opportunityId,
    int junctionId,
  ) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final uri = Uri.parse(
      '$_baseUrl/opportunities/$opportunityId/products/$junctionId',
    );

    final response = await http.delete(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return Opportunity.fromJson(json.decode(response.body));
    } else {
      final errorData = json.decode(response.body);
      throw Exception('Xóa hàng hóa thất bại: ${errorData['message']}');
    }
  }

  Future<Opportunity> addProductToOpportunity(
    int opportunityId,
    Map<String, dynamic> data,
  ) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    // API: /api/opportunities/123/products
    final uri = Uri.parse('$_baseUrl/opportunities/$opportunityId/products');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(
        data,
      ), // Gửi { "productId": 1, "quantity": 2, "unitPrice": 100000 }
    );

    if (response.statusCode == 201) {
      // Backend trả về Opportunity đã cập nhật
      return Opportunity.fromJson(json.decode(response.body));
    } else {
      final errorData = json.decode(response.body);
      throw Exception('Thêm hàng hóa thất bại: ${errorData['message']}');
    }
  }

  Future<Opportunity> updateOpportunity(
    int id,
    Map<String, dynamic> data,
  ) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final uri = Uri.parse('$_baseUrl/opportunities/$id');

    final response = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(data),
    );

    if (response.statusCode == 200) {
      // Backend trả về data mới, parse nó
      return Opportunity.fromJson(json.decode(response.body));
    } else {
      final errorData = json.decode(response.body);
      throw Exception('Cập nhật thất bại: ${errorData['message']}');
    }
  }

  Future<Opportunity> fetchOpportunityDetail(int id) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final uri = Uri.parse('$_baseUrl/opportunities/$id');

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      // Cập nhật Opportunity.fromJson để parse đầy đủ Customer, Contacts, Addresses...
      return Opportunity.fromJson(data);
    } else {
      throw Exception('Failed to load opportunity detail');
    }
  }

  Future<Map<String, dynamic>> fetchOpportunities({
    String? searchTerm,
    int? customerId,
    int? leadId,
    DateTime? fromDate,
    DateTime? toDate,
    String? stage,
  }) async {
    // final token = await authRepository.getToken();
    // if (token == null) throw Exception('Chưa đăng nhập');
    final token = await authRepository.getToken();
    final queryParams = {
      if (searchTerm != null && searchTerm.isNotEmpty) 'search': searchTerm,
      if (customerId != null) 'customerId': customerId.toString(),
      if (leadId != null) 'leadId': leadId.toString(),
      if (stage != null) 'stage': stage,
      if (fromDate != null) 'fromDate': fromDate.toIso8601String(),
      if (toDate != null) 'toDate': toDate.toIso8601String(),
    };

    final uri = Uri.parse(
      '$_baseUrl/opportunities',
    ).replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      // Parse dữ liệu từ mảng 'stages'
      final List<OpportunityStageGroup> stages =
          (data['stages'] as List)
              .map((item) => OpportunityStageGroup.fromJson(item))
              .toList();

      return {
        'totalCount': data['totalCount'],
        'totalAmount': data['totalAmount'],
        'stages': stages, // Trả về danh sách đã parse
      };
    } else {
      throw Exception('Failed to load opportunities');
    }
  }

  Future<Opportunity> createOpportunity(Map<String, dynamic> data) async {
    final token = await authRepository.getToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/opportunities'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      // Parse JSON trả về thành Object
      return Opportunity.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Tạo cơ hội thất bại: ${response.body}');
    }
  }

  Future<void> linkOrdersToOpportunity(int oppId, List<int> orderIds) async {
    final token = await authRepository.getToken();
    // Gọi API Backend
    final uri = Uri.parse('$_baseUrl/opportunities/$oppId/link-orders');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      }, // Auth headers
      body: jsonEncode({'orderIds': orderIds}),
    );

    if (response.statusCode != 200) throw Exception('Lỗi liên kết đơn hàng');
  }

  Future<void> linkContactsToOpportunity(
    int oppId,
    List<int> contactIds,
  ) async {
    final token = await authRepository.getToken();
    // Gọi API Backend
    final uri = Uri.parse('$_baseUrl/opportunities/$oppId/link-contacts');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      }, // Auth headers
      body: jsonEncode({'contactIds': contactIds}),
    );

    if (response.statusCode != 200) throw Exception('Lỗi liên kết liên hệ');
  }
}
