import 'dart:convert';
import 'package:crm_flutter_app/dashboard/repository/member_target.dart';
import 'package:crm_flutter_app/unit/model/unit_target_model.dart';
import 'package:crm_flutter_app/unit/view/yearly_stat_model.dart';
import 'package:http/http.dart' as http;
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import '../model/unit_model.dart';

class UnitRepository {
  final AuthRepository authRepository;
  // Nhớ đổi IP nếu cần
  final String baseUrl = "http://localhost:8000/api/units";

  UnitRepository({required this.authRepository});

  Future<List<Map<String, dynamic>>> fetchSimpleUnits() async {
    final token = await authRepository.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/list/simple'), // Gọi API vừa tạo
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    return [];
  }

  Future<List<YearlyStatModel>> fetchYearlyStats(int unitId, int year) async {
    final token = await authRepository.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/$unitId/stats/yearly?year=$year'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => YearlyStatModel.fromJson(e)).toList();
    }
    throw Exception('Lỗi tải thống kê năm');
  }

  Future<List<MemberTargetModel>> fetchMemberTargets(
    int unitId,
    int month,
    int year,
  ) async {
    final token = await authRepository.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/$unitId/members/targets?month=$month&year=$year'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => MemberTargetModel.fromJson(e)).toList();
    }
    throw Exception('Lỗi tải KPI nhân viên: ${response.body}');
  }

  // 2. Lưu KPI cho một nhân viên cụ thể
  Future<void> saveMemberTarget({
    required int unitId,
    required int userId,
    required int month,
    required int year,
    required double monthAmount,
    required double quarterAmount,
    required double yearAmount,
  }) async {
    final token = await authRepository.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/$unitId/members/save-target'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'userId': userId,
        'month': month,
        'year': year,
        'monthAmount': monthAmount,
        'quarterAmount': quarterAmount,
        'yearAmount': yearAmount,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Lỗi lưu KPI nhân viên: ${response.body}');
    }
  }

  Future<void> saveBatchTargets({
    required int unitId,
    required int month,
    required int year,
    required double monthAmount,
    required double quarterAmount,
    required double yearAmount,
  }) async {
    final token = await authRepository.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/$unitId/targets/batch'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'month': month,
        'year': year,
        'monthAmount': monthAmount,
        'quarterAmount': quarterAmount,
        'yearAmount': yearAmount,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Lỗi lưu chỉ tiêu: ${response.body}');
    }
  }

  Future<List<UnitTargetModel>> fetchUnitTargets(int month, int year) async {
    final token = await authRepository.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/targets/summary?month=$month&year=$year'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => UnitTargetModel.fromJson(e)).toList();
    }
    throw Exception('Lỗi tải bảng chỉ tiêu');
  }

  Future<void> setTarget(int unitId, int month, int year, double amount) async {
    final token = await authRepository.getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/$unitId/targets'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({'month': month, 'year': year, 'amount': amount}),
    );

    if (response.statusCode != 200) {
      throw Exception('Đặt chỉ tiêu thất bại: ${response.body}');
    }
  }

  Future<List<UnitModel>> fetchAllUnits() async {
    final token = await authRepository.getToken();
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => UnitModel.fromJson(e)).toList();
    }
    throw Exception('Lỗi tải danh sách Unit');
  }

  // Lấy chi tiết (để xem members)
  Future<UnitModel> fetchUnitDetail(int id) async {
    final token = await authRepository.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return UnitModel.fromJson(json.decode(response.body));
    }
    throw Exception('Lỗi tải chi tiết Unit');
  }

  Future<void> createUnit(String name, String code) async {
    final token = await authRepository.getToken();
    await http.post(
      Uri.parse(baseUrl),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({'name': name, 'code': code}),
    );
  }

  Future<void> addMember(int unitId, int userId) async {
    final token = await authRepository.getToken();
    await http.post(
      Uri.parse('$baseUrl/$unitId/members'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({'userId': userId}),
    );
  }
}
