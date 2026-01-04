import 'dart:convert';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:http/http.dart' as http;

class RouteRepository {
  final AuthRepository authRepository;
  final String baseUrl = 'http://192.168.1.17:8000/api'; // Thay IP của bạn

  RouteRepository({required this.authRepository});

  Future<Map<String, dynamic>> getRouteStats() async {
    final token = await authRepository.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/visits/stats'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json['data'];
    } else {
      throw Exception('Lỗi tải thống kê: ${response.statusCode}');
    }
  }
}
