import 'dart:convert';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:http/http.dart' as http; // Hoặc dùng Dio tùy bạn
import '../model/user_model.dart';

class UserManagementRepository {
  final String baseUrl =
      "http://192.168.1.17:8000/api/users"; // Đổi localhost thành IP nếu chạy máy thật

  // Lấy token từ AuthRepository hoặc truyền vào
  final AuthRepository authRepository;
  UserManagementRepository({required this.authRepository});

  Future<void> inviteUser({required String email}) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse(
      'http://192.168.1.17:8000/api/auth/invite',
    ); // Sửa lại URL API của bạn

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'email': email}),
    );

    if (response.statusCode != 200) {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Gửi lời mời thất bại');
    }
  }

  Future<Map<String, String>> _getHeaders() async {
    // Gọi hàm getToken() có sẵn trong AuthRepository của bạn
    final token = await authRepository.getToken();

    if (token == null) {
      throw Exception('Không tìm thấy token (Chưa đăng nhập)');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token', // Gắn token vào đây
    };
  }

  Future<List<UserModel>> fetchUsers() async {
    final headers = await _getHeaders();
    final response = await http.get(Uri.parse(baseUrl), headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => UserModel.fromJson(e)).toList();
    } else {
      throw Exception('Không tải được danh sách user');
    }
  }

  Future<void> updateUser(int id, String role, String status) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: headers,
      body: json.encode({'role': role, 'status': status}),
    );

    if (response.statusCode != 200) {
      throw Exception('Cập nhật thất bại');
    }
  }
}
