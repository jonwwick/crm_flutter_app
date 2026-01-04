import 'dart:convert';
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:http/http.dart' as http;

class DashboardRepository {
  final AuthRepository authRepository;
  final String _baseUrl = 'http://192.168.1.17:8000/api';

  const DashboardRepository({required this.authRepository});

  Future<Map<String, dynamic>> getWebDashboardStats({
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final queryParams = <String, String>{};
    if (fromDate != null && toDate != null) {
      queryParams['fromDate'] = fromDate.toIso8601String();
      queryParams['toDate'] = toDate.toIso8601String();
    }

    // Gọi API /stats (API chi tiết cho Web)
    final response = await http.get(
      Uri.parse(
        '$_baseUrl/dashboard/stats',
      ).replace(queryParameters: queryParams),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;

      List<double> weeklyRevenue = [0, 0, 0, 0, 0, 0, 0];
      if (data['weeklyRevenue'] != null) {
        weeklyRevenue = List<double>.from(
          (data['weeklyRevenue'] as List).map((e) => (e as num).toDouble()),
        );
      }

      // Map dữ liệu từ API /stats vào format mà UI Web cần
      return {
        'totalRevenue': data['totalSales'] ?? 0,
        'newOrders': data['orders'] ?? 0,
        'totalCustomers': data['newCustomerCount'] ?? 0,
        'totalProducts': 0, // API chưa có, để 0 hoặc gọi thêm API product count
        'totalNetRevenue': data['totalNetRevenue'] ?? 0, // Thực thu
        'totalReceivable': data['totalReceivable'] ?? 0,
        'recentOrders':
            (data['recentOrders'] as List?)
                ?.map(
                  (order) => {
                    'customerName': order['customer']?['name'] ?? 'Khách lẻ',
                    'status': order['deliveryStatus'] ?? order['status'],
                    'createdAt': order['createdAt'],
                    'totalAmount': order['totalAmount'],
                  },
                )
                .toList() ??
            [],
        'weeklyRevenue': weeklyRevenue,
        'topEmployees': data['topEmployees'] ?? 0,
        'unitRevenue': data['unitRevenue'] ?? [],
        'salesTargetTable': data['salesTargetTable'],
      };
    } else {
      throw Exception('Lỗi tải dữ liệu Web Dashboard: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getShipperStats() async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final response = await http.get(
      Uri.parse('$_baseUrl/dashboard/shipper'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Lỗi khi tải tổng quan.');
    }
  }

  Future<Map<String, dynamic>> getOverviewStats({
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final queryParams = <String, String>{};
    if (fromDate != null && toDate != null) {
      queryParams['fromDate'] = fromDate.toIso8601String();
      queryParams['toDate'] = toDate.toIso8601String();
    }

    final response = await http.get(
      Uri.parse(
        '$_baseUrl/dashboard/overview',
      ).replace(queryParameters: queryParams),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Lỗi khi tải tổng quan.');
    }
  }

  // ✅ Fetch Hoạt động
  Future<Map<String, dynamic>> getActivityStats({
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final queryParams = <String, String>{};
    if (fromDate != null && toDate != null) {
      queryParams['fromDate'] = fromDate.toIso8601String();
      queryParams['toDate'] = toDate.toIso8601String();
    }

    final response = await http.get(
      Uri.parse(
        '$_baseUrl/dashboard/activity',
      ).replace(queryParameters: queryParams),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Lỗi khi tải hoạt động.');
    }
  }

  // ✅ Fetch Mục tiêu doanh số
  Future<Map<String, dynamic>> getSalesTargetStats({
    DateTime? fromDate,
    DateTime? toDate,
    String type = 'month', // ✅ Thêm default value
  }) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final queryParams = <String, String>{'type': type};
    if (fromDate != null && toDate != null) {
      queryParams['fromDate'] = fromDate.toIso8601String();
      queryParams['toDate'] = toDate.toIso8601String();
    }

    final response = await http.get(
      Uri.parse(
        '$_baseUrl/dashboard/sales-target',
      ).replace(queryParameters: queryParams),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Lỗi khi tải mục tiêu doanh số.');
    }
  }

  // ✅ Fetch Thống kê đơn hàng
  Future<Map<String, dynamic>> getOrderReportStats({
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final queryParams = <String, String>{};
    if (fromDate != null && toDate != null) {
      queryParams['fromDate'] = fromDate.toIso8601String();
      queryParams['toDate'] = toDate.toIso8601String();
    }

    final response = await http.get(
      Uri.parse(
        '$_baseUrl/dashboard/order-report',
      ).replace(queryParameters: queryParams),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Lỗi khi tải thống kê đơn hàng.');
    }
  }

  Future<Map<String, dynamic>> getDashboardStats({
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final queryParams = <String, String>{};
    if (fromDate != null && toDate != null) {
      queryParams['fromDate'] = fromDate.toIso8601String();
      queryParams['toDate'] = toDate.toIso8601String();
    }

    final response = await http.get(
      Uri.parse(
        '$_baseUrl/dashboard/stats',
      ).replace(queryParameters: queryParams),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Lỗi khi tải dashboard.');
    }
  }
}
