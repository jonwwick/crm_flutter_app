import 'dart:convert';
import 'package:crm_flutter_app/features/monitoring/model/monitoring_user.dart';
import 'package:http/http.dart' as http;
import 'package:crm_flutter_app/auth/repository/auth_repository.dart'; // Import AuthRepo của bạn

class MonitoringRepository {
  final AuthRepository authRepository;
  final String baseUrl = 'http://192.168.1.17:8000/api'; // IP của bạn

  MonitoringRepository({required this.authRepository});

  Future<List<MonitoringUser>> getMonitoringUsers() async {
    final token = await authRepository.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/monitoring/users'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List data = json['data'];
      return data.map((e) => MonitoringUser.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load monitoring list');
    }
  }
}
