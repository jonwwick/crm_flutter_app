import 'dart:convert';

import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/features/customer/model/customer_model.dart';
import 'package:crm_flutter_app/features/customer/models/industry_model.dart';
import 'package:crm_flutter_app/features/customer/models/sector_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class CustomerRepository {
  final String _baseUrl = 'http://192.168.1.17:8000/api';
  final AuthRepository authRepository;
  CustomerRepository({required this.authRepository});

  // Gỡ đơn hàng (Set customerId = null)
  Future<void> unlinkOrder(int orderId) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/orders/$orderId/unlink-customer');
    // Hoặc dùng route chung /customers/unlink-order tuỳ cách bạn thiết kế

    final response = await http.patch(
      // Dùng PATCH vì chỉ update 1 trường
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) throw Exception('Lỗi gỡ đơn hàng');
  }

  // Gỡ cơ hội
  Future<void> unlinkOpportunity(int oppId) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/opportunities/$oppId/unlink-customer');

    final response = await http.patch(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) throw Exception('Lỗi gỡ cơ hội bán hàng');
  }

  // Gỡ liên hệ
  Future<void> unlinkContact(int contactId) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/contacts/$contactId/unlink-customer');

    final response = await http.patch(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) throw Exception('Lỗi gỡ liên hệ');
  }

  Future<void> linkOrdersToCustomer(int customerId, List<int> orderIds) async {
    final token = await authRepository.getToken();
    // Gọi API Backend
    final uri = Uri.parse('$_baseUrl/customers/$customerId/link-orders');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'orderIds': orderIds}),
    );

    if (response.statusCode != 200) throw Exception('Lỗi liên kết đơn hàng');
  }

  Future<void> linkOpportunitiesToCustomer(
    int customerId,
    List<int> oppIds,
  ) async {
    final token = await authRepository.getToken();
    // Gọi API Backend
    final uri = Uri.parse('$_baseUrl/customers/$customerId/link-opportunities');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'opportunityIds': oppIds}),
    );

    if (response.statusCode != 200) throw Exception('Lỗi liên kết cơ hội');
  }

  Future<void> linkContactsToCustomer(
    int customerId,
    List<int> contactIds,
  ) async {
    final token = await authRepository.getToken();
    // Gọi API Backend
    final uri = Uri.parse('$_baseUrl/customers/$customerId/link-contacts');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'contactIds': contactIds}),
    );

    if (response.statusCode != 200) throw Exception('Lỗi liên kết liên hệ');
  }

  Future<Customer> fetchCustomerDetail(int id) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final uri = Uri.parse('$_baseUrl/customers/$id');
    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      // Model Customer của bạn sẽ parse toàn bộ
      return Customer.fromJson(json.decode(response.body));
    } else {
      final errorData = json.decode(response.body);
      throw Exception('Tải chi tiết thất bại: ${errorData['message']}');
    }
  }

  Future<Customer> updateCustomer(
    int customerId,
    Map<String, dynamic> customerData,
  ) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final response = await http.put(
      Uri.parse('$_baseUrl/customers/$customerId'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(
        customerData..removeWhere((key, value) => value == null),
      ),
    );

    if (response.statusCode == 200) {
      return Customer.fromJson(jsonDecode(response.body));
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Cập nhật khách hàng thất bại');
    }
  }

  Future<void> deleteCustomer(int customerId) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập.');

    final response = await http.delete(
      Uri.parse('$_baseUrl/customers/$customerId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      // Xử lý lỗi
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Xóa khách hàng thất bại');
    }
  }

  Future<Map<String, dynamic>> getCustomers({
    int page = 1,
    int limit = 20,
    String? search,
    DateTime? fromDate,
    DateTime? toDate,
    bool hasOrders = false,
  }) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    var queryParams = {'page': page.toString(), 'limit': limit.toString()};

    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    if (fromDate != null && toDate != null) {
      queryParams['fromDate'] = fromDate.toIso8601String();
      queryParams['toDate'] = toDate.toIso8601String();
    }

    if (hasOrders) {
      queryParams['hasOrders'] = 'true';
    }

    var uri = Uri.parse(
      '$_baseUrl/customers/',
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      // 1. Giải mã bằng UTF-8 để đảm bảo tiếng Việt hiển thị đúng
      final data = json.decode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200) {
        // 2. Kiểm tra để đảm bảo dữ liệu trả về có cấu trúc đúng
        if (data == null || data['customers'] is! List) {
          throw Exception('Dữ liệu trả về từ API không hợp lệ.');
        }

        final List<Customer> customers =
            (data['customers'] as List)
                .map((jsonCustomer) => Customer.fromJson(jsonCustomer))
                .toList();

        return {'customers': customers, 'totalItems': data['totalItems'] ?? 0};
      } else {
        // 3. Lấy thông báo lỗi chi tiết từ server nếu có
        final errorMessage =
            data['message'] ?? 'Lỗi khi tải danh sách KH tiềm năng.';
        throw Exception(errorMessage);
      }
    } catch (e) {
      // Bắt các lỗi mạng, lỗi parsing JSON, etc.
      print("Lỗi trong getLeads: $e"); // Log lỗi để debug
      throw Exception(
        'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại kết nối mạng.',
      );
    }
  }

  Future<Customer> createCustomer(Map<String, dynamic> customerData) async {
    final token = await authRepository.getToken();
    if (token == null) {
      throw Exception('Không tìm thấy token. Vui lòng đăng nhập lại.');
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/customers'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(customerData),
    );
    if (response.statusCode == 201) {
      final responseBody = json.decode(response.body);
      return Customer.fromJson(responseBody);
    } else {
      final errorData = json.decode(response.body);
      final message = errorData['message'] ?? 'Lỗi không xác định';
      throw Exception('Thất bại: $message');
    }
  }

  Future<List<Sector>> getSectors() async {
    print('🌐 [CustomerRepository] Gọi API GET /sectors');
    final token = await authRepository.getToken();
    if (token == null) {
      print('❌ [CustomerRepository] Chưa đăng nhập');
      throw Exception('Chưa đăng nhập.');
    }

    final response = await http.get(
      Uri.parse('$_baseUrl/attributes/sectors'),
      headers: {'Authorization': 'Bearer $token'},
    );
    print('📡 [CustomerRepository] Response status: ${response.statusCode}');
    print('🔑 [CustomerRepository] Token: ${token.substring(0, 20)}...');
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Sector.fromJson(json)).toList();
    } else {
      throw Exception('Lỗi khi tải danh sách lĩnh vực.');
    }
  }

  Future<List<Industry>> getIndustriesBySector(int sectorId) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final response = await http.get(
      Uri.parse('$_baseUrl/attributes/industry/$sectorId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      print('✅ [CustomerRepository] Parsed ${data.length} sectors');
      return data.map((json) => Industry.fromJson(json)).toList();
    } else {
      print(
        '❌ [CustomerRepository] Error ${response.statusCode}: ${response.body}',
      );
      throw Exception('Lỗi khi tải danh sách ngành nghề.');
    }
  }
}
