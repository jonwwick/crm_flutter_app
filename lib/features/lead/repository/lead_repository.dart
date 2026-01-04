import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/features/lead/model/lead_model.dart';

class LeadRepository {
  final AuthRepository authRepository;
  final String _baseUrl = 'http://192.168.1.17:8000/api'; // IP của bạn

  LeadRepository({required this.authRepository});

  Future<void> deleteLead(int leadId) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');
    final response = await http.delete(
      Uri.parse('$_baseUrl/leads/$leadId'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      print('✅ [Repository] Xóa lead thành công');
      return; // Không trả về gì, chỉ xóa thành công
    } else if (response.statusCode == 204) {
      // Một số API trả về 204 No Content khi xóa thành công
      print('✅ [Repository] Xóa lead thành công (204 No Content)');
      return;
    } else if (response.statusCode == 404) {
      print('❌ [Repository] Lead không tồn tại');
      throw Exception('Lead không tồn tại hoặc đã bị xóa');
    } else if (response.statusCode == 401) {
      print('❌ [Repository] Token không hợp lệ');
      throw Exception('Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại');
    } else if (response.statusCode == 403) {
      print('❌ [Repository] Không có quyền xóa');
      throw Exception('Bạn không có quyền xóa lead này');
    } else {
      print('❌ [Repository] Lỗi ${response.statusCode}: ${response.body}');
      try {
        final errorData = json.decode(response.body);
        throw Exception(
          errorData['message'] ??
              'Lỗi khi xóa lead (Code: ${response.statusCode})',
        );
      } catch (e) {
        throw Exception('Lỗi khi xóa lead (Code: ${response.statusCode})');
      }
    }
  }

  Future<Lead> getLeadById(int leadId) async {
    print('🌐 [Repository] Gọi API GET /leads/$leadId');
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final response = await http.get(
      Uri.parse('$_baseUrl/leads/$leadId'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    print('📡 [Repository] Response status: ${response.statusCode}');
    print('📦 [Repository] Response body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('✅ [Repository] Parse thành công lead: ${data['fullName']}');

      return Lead.fromJson(data);
    } else {
      print('❌ [Repository] Lỗi ${response.statusCode}: ${response.body}');
      try {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Lỗi khi tải thông tin lead.');
      } catch (e) {
        throw Exception(
          'Lỗi khi tải thông tin lead (Code: ${response.statusCode}).',
        );
      }
    }
  }

  Future<Map<String, dynamic>> getLeads({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập.');

    // Giữ nguyên logic tạo URI của bạn vì nó đã đúng
    var uri = Uri.parse('$_baseUrl/leads?page=$page&limit=$limit');
    if (search != null && search.isNotEmpty) {
      uri = uri.replace(
        queryParameters: {'search': search, ...uri.queryParameters},
      );
    }

    try {
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      // 1. Giải mã bằng UTF-8 để đảm bảo tiếng Việt hiển thị đúng
      final data = json.decode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200) {
        // 2. Kiểm tra để đảm bảo dữ liệu trả về có cấu trúc đúng
        if (data == null || data['leads'] is! List) {
          throw Exception('Dữ liệu trả về từ API không hợp lệ.');
        }

        final List<Lead> leads =
            (data['leads'] as List)
                .map((jsonLead) => Lead.fromJson(jsonLead))
                .toList();

        // Sử dụng `?? 0` để phòng trường hợp server không trả về totalItems
        return {'leads': leads, 'totalItems': data['totalItems'] ?? 0};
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

  Future<Lead> updateLead(int leadId, Map<String, dynamic> leadData) async {
    print('📤 [Repository] Full data to send:');
    print(json.encode(leadData));
    final token = await authRepository.getToken();
    if (token == null) {
      throw Exception('Chưa đăng nhập hoặc token hết hạn');
    }

    final response = await http.put(
      Uri.parse('$_baseUrl/leads/$leadId'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(leadData..removeWhere((key, value) => value == null)),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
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
      return Lead.fromJson(jsonDecode(response.body));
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

  // === THÊM HÀM TẠO LEAD MỚI ===
  Future<Lead> createLead(Map<String, dynamic> leadData) async {
    final token = await authRepository.getToken();
    if (token == null) {
      throw Exception('Chưa đăng nhập hoặc token đã hết hạn.');
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/leads'), // Endpoint tạo Lead
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      // Lọc bỏ các giá trị null trước khi gửi đi (quan trọng)
      body: jsonEncode(leadData..removeWhere((key, value) => value == null)),
    );

    if (response.statusCode == 201) {
      final responseData = jsonDecode(response.body);

      // Backend có thể trả về lead trực tiếp hoặc trong 1 key
      final leadData =
          responseData is Map && responseData.containsKey('lead')
              ? responseData['lead']
              : responseData;
      print('✅ [LeadRepository] Lead created: ${leadData['full_name']}');

      // Nếu thành công, parse Lead mới tạo và trả về (backend trả về Lead mới)
      return Lead.fromJson(jsonDecode(response.body));
    } else {
      try {
        final errorData = jsonDecode(response.body);
        // Cố gắng lấy thông báo lỗi chi tiết từ backend
        String errorMessage = errorData['message'] ?? 'Lỗi không xác định.';
        if (errorData['errors'] != null && errorData['errors'] is List) {
          final errorsList = (errorData['errors'] as List)
              .map((e) => "${e['field']}: ${e['message']}")
              .join('\n');
          errorMessage += '\nChi tiết:\n$errorsList';
        }
        throw Exception('Tạo KH tiềm năng thất bại.\n$errorMessage');
      } catch (e) {
        // Nếu parse lỗi không thành công
        throw Exception(
          'Tạo KH tiềm năng thất bại (Code: ${response.statusCode}).',
        );
      }
    }
  }

  Future<Map<String, dynamic>> previewLeads(File file) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final dio = Dio();
    String fileName = file.path.split('/').last;
    FormData formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(file.path, filename: fileName),
    });

    try {
      final response = await dio.post(
        '$_baseUrl/leads/import/preview',
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 400) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Lỗi server (Code: ${response.statusCode})');
      }
    } on DioException catch (e) {
      // Xử lý lỗi mạng hoặc server 500
      String errorMessage = 'Lỗi kết nối hoặc server';
      if (e.error != null && e.response!.data is Map) {
        errorMessage = e.response!.data['message'] ?? errorMessage;
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Lỗi không xác định khi upload file');
    }
  }

  // === THÊM HÀM IMPORT ===
  Future<Map<String, dynamic>> confirmImportLeads(File file) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập.');

    final dio = Dio();
    String fileName = file.path.split('/').last;
    FormData formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(file.path, filename: fileName),
    });

    try {
      final response = await dio.post(
        '$_baseUrl/leads/import',
        data: formData,
        // === QUAN TRỌNG: KHÔNG VALIDATE STATUS Ở ĐÂY ===
        // Để Dio không tự động ném lỗi cho status 400
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          validateStatus: (status) {
            // Chấp nhận cả status 200 và 400 là thành công (về mặt nhận response)
            return status != null && (status == 200 || status == 400);
          },
        ),
      );
      // Trả về dữ liệu JSON nhận được
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      // Xử lý lỗi mạng hoặc server 500
      String errorMessage = 'Lỗi kết nối hoặc server.';
      if (e.response != null && e.response!.data is Map) {
        errorMessage = e.response!.data['message'] ?? errorMessage;
        // Trả về cấu trúc lỗi chuẩn nếu có thể
        return {
          'message': errorMessage,
          'errors': e.response!.data['errors'] ?? [],
          'successfulImports': e.response!.data['successfulImports'] ?? 0,
        };
      } else if (e.response != null) {
        // Trường hợp server trả lỗi không phải JSON
        return {
          'message':
              'Lỗi server (${e.response?.statusCode}): ${e.response?.statusMessage}',
          'errors': [],
          'successfulImports': 0,
        };
      }
      throw Exception(errorMessage); // Ném lỗi nếu không có response
    } catch (e) {
      throw Exception('Lỗi không xác định khi upload file.');
    }
  }
}
