import 'dart:convert';
import 'package:crm_flutter_app/features/admin_management/model/user_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthRepository {
  final String _baseUrl = 'http://192.168.1.17:8000/api';
  final _storage = const FlutterSecureStorage();
  final String _tokenKey = 'user_token';

  Future<void> setupAccount({
    required String email,
    required String token,
    required String password,
  }) async {
    final uri = Uri.parse('$_baseUrl/auth/setup-account');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'token': token, 'password': password}),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Kích hoạt thất bại');
    }
  }

  Future<String> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['token'];
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Đăng nhập thất bại');
    }
  }

  Future<void> register(String fullName, String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'name': fullName,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode != 200) {
      final errData = jsonDecode(response.body);
      throw Exception(errData['message'] ?? 'Đăng ký thất bại');
    }
  }

  Future<void> persistToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  Future<bool> hasToken() async {
    final token = await _storage.read(key: _tokenKey);
    return token != null;
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  Future<UserModel> getCurrentUser(String token) async {
    final uri = Uri.parse('$_baseUrl/auth/me'); // hoặc /users/me
    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return UserModel.fromJson(data['user'] ?? data);
    } else {
      throw Exception('Không thể lấy thông tin user');
    }
  }

  Future<void> updateFcmToken(String fcmToken) async {
    final token = await getToken();
    if (token == null) {
      print("⚠️ [AuthRepo] Không tìm thấy token đăng nhập");
      return;
    }

    // ⚠️ LƯU Ý: Nếu chạy máy ảo Android, phải dùng IP máy tính hoặc 10.0.2.2
    // Không dùng 'localhost'
    final uri = Uri.parse('$_baseUrl/users/fcm-token');
    // Hoặc kiểm tra lại xem route của bạn là /auth/fcm-token hay /users/fcm-token?

    print("🚀 [AuthRepo] Đang gửi FCM Token lên: $uri");
    print("🔑 Token: $fcmToken");

    try {
      final response = await http.put(
        uri,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'fcmToken': fcmToken}),
      );

      if (response.statusCode == 200) {
        print("✅ [AuthRepo] Cập nhật FCM Token THÀNH CÔNG");
      } else {
        print(
          "❌ [AuthRepo] Lỗi Backend: ${response.statusCode} - ${response.body}",
        );
      }
    } catch (e) {
      print("❌ [AuthRepo] Lỗi kết nối mạng: $e");
    }
  }
}
