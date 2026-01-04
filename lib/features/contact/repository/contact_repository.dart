import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/features/contact/model/contact_model.dart'; // BẠN SẼ CẦN TẠO FILE NÀY

class ContactRepository {
  final AuthRepository authRepository;
  final String _baseUrl = 'http://192.168.1.17:8000/api';

  ContactRepository({required this.authRepository});

  Future<void> unlinkOrder(int orderId) async {
    final token = await authRepository.getToken();
    // Gọi API set contactId của Order về null
    final uri = Uri.parse('$_baseUrl/orders/$orderId/unlink-contact');

    final response = await http.patch(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) throw Exception('Lỗi gỡ đơn hàng');
  }

  // Gỡ cơ hội bán hàng (Xóa khỏi bảng trung gian)
  Future<void> unlinkOpportunity(int contactId, int opportunityId) async {
    final token = await authRepository.getToken();
    // Gọi API xóa liên kết trong bảng trung gian
    final uri = Uri.parse('$_baseUrl/contacts/$contactId/unlink-opportunity');

    final response = await http.post(
      // Dùng POST để gửi body
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'opportunityId': opportunityId}),
    );

    if (response.statusCode != 200) throw Exception('Lỗi gỡ cơ hội bán hàng');
  }

  Future<void> linkOpportunitiesToContact(
    int contactId,
    List<int> oppIds,
  ) async {
    final token = await authRepository.getToken();
    // Gọi API Backend
    final uri = Uri.parse('$_baseUrl/contacts/$contactId/link-opportunities');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      }, // Auth headers
      body: jsonEncode({'opportunityIds': oppIds}),
    );

    if (response.statusCode != 200) throw Exception('Lỗi liên kết cơ hội');
  }

  Future<void> linkOrdersToContact(int contactId, List<int> orderIds) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse(
      '$_baseUrl/contacts/$contactId/link-orders',
    ); // API backend

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'orderIds': orderIds}),
    );

    if (response.statusCode != 200) throw Exception('Lỗi liên kết đơn hàng');
  }

  Future<void> updateContactRoles(int contactId, List<String> roles) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final uri = Uri.parse('$_baseUrl/contacts/$contactId/roles');

    final response = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({'roles': roles}), // Gửi mảng roles
    );

    if (response.statusCode != 200) {
      final errorData = json.decode(response.body);
      throw Exception('Cập nhật vai trò thất bại: ${errorData['message']}');
    }
  }

  Future<Map<String, dynamic>> fetchContacts({
    int page = 1,
    int limit = 10,
    String? searchTerm,
    // Bạn có thể thêm tham số `filters` nếu cần
  }) async {
    // Lấy token (giống hệt cách bạn làm ở LeadRepository)
    final token = await authRepository.getToken();
    if (token == null) {
      throw Exception('User not authenticated');
    }

    // Xây dựng query parameters
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      if (searchTerm != null && searchTerm.isNotEmpty) 'search': searchTerm,
      // if (filters != null) 'filters': json.encode(filters),
    };

    final uri = Uri.parse(
      '$_baseUrl/contacts',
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

      // Parse dữ liệu từ key 'contacts' (giống như 'leads' bên kia)
      final List<Contact> contacts =
          (data['contacts'] as List)
              .map((item) => Contact.fromJson(item))
              .toList();

      return {
        'totalItems': data['totalItems'],
        'contacts': contacts, // Trả về danh sách đã parse
      };
    } else {
      throw Exception('Failed to load contacts');
    }
  }

  Future<Contact> fetchContactDetail(int id) async {
    final token = await authRepository.getToken();

    if (token == null) throw Exception('Chưa đăng nhập');
    final response = await http.get(
      Uri.parse('$_baseUrl/contacts/$id'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('[Contact] data: $data');

      return Contact.fromJson(data);
    } else {
      print('❌ [Contact] Lỗi ${response.statusCode}: ${response.body}');
      try {
        final errorData = json.decode(response.body);
        throw Exception(
          errorData['message'] ?? 'Lỗi khi tải thông tin contact.',
        );
      } catch (e) {
        throw Exception(
          'Lỗi khi tải thông tin contact (Code: ${response.statusCode}).',
        );
      }
    }
  }

  Future<Contact> createContact(Map<String, dynamic> data) async {
    final token = await authRepository.getToken();

    if (token == null) throw Exception('Chưa đănng nhập');

    final response = await http.post(
      Uri.parse('$_baseUrl/contacts'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final responseData = jsonDecode(response.body);

      // Backend có thể trả về contact trực tiếp hoặc trong 1 key
      final contactData =
          responseData is Map && responseData.containsKey('contact')
              ? responseData['contact']
              : responseData;

      print(
        '✅ [ContactRepository] Contact created: ${contactData['full_name']}',
      );

      return Contact.fromJson(contactData);
    } else if (response.statusCode != 201) {
      final errorData = json.decode(response.body);
      final message = errorData['message'] ?? 'Lỗi không xác định';
      throw Exception('Thất bại: $message');
    } else {
      print(
        '❌ [ContactRepository] Error ${response.statusCode}: ${response.body}',
      );
      try {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Lỗi khi tạo liên hệ.');
      } catch (e) {
        throw Exception('Lỗi khi tạo liên hệ (Code: ${response.statusCode}).');
      }
    }
  }

  Future<Contact> updateContact(int id, Map<String, dynamic> data) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhâp');

    final response = await http.put(
      Uri.parse('$_baseUrl/contacts/$id'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data..removeWhere((key, value) => value == null)),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);

      print('✅ [Repository] Update thành công');

      // Kiểm tra xem response có trả về addresses không
      if (responseData.containsKey('addresses')) {
        print(
          '🏠 [Repository] Response có addresses: ${responseData['addresses']}',
        );
      } else {
        print(
          '⚠️ [Repository] Response KHÔNG có addresses - cần fetch lại lead detail',
        );
      }

      return Contact.fromJson(jsonDecode(response.body));
    } else {
      print('❌ [Repository] Update failed with status ${response.statusCode}');

      try {
        final errData = jsonDecode(response.body);
        print('❌ [Repository] Error message: ${errData['message']}');

        String errorMessage = errData['message'] ?? 'Lỗi không xác định';
        if (errData['errors'] != null && errData['message'] is List) {
          final errorList = (errData['errors'] as List)
              .map((e) => "$e[field]: $e['message]")
              .join('\n');
          errorMessage += '\nChi tiết:\n$errorList';
        }
        throw Exception('Cập nhật KH tiềm năng thất bại.\n$errorMessage');
      } catch (e) {
        print('❌ [Repository] Cannot parse error: $e');

        throw Exception(
          'Cập nhật KH tiềm năng thất bại (Code: ${response.statusCode}).',
        );
      }
    }
  }

  Future<void> deleteContact(int contactId) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhâp');
    final response = await http.delete(
      Uri.parse('$_baseUrl/contacts/$contactId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      // Xử lý lỗi
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Xóa khách hàng thất bại');
    }
  }
}
