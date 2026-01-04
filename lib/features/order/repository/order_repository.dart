import 'dart:convert';

import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/features/order/model/approval_history_model.dart';
import 'package:crm_flutter_app/features/order/model/order_model.dart';
import 'package:http/http.dart' as http;

class OrderRepository {
  final AuthRepository authRepository;
  final String _baseUrl = 'http://192.168.1.17:8000/api';

  OrderRepository({required this.authRepository});

  Future<void> addContactsToOrder(int orderId, List<int> contactIds) async {
    try {
      final token = await authRepository.getToken();
      final uri = Uri.parse('$_baseUrl/orders/add-contacts');
      // Giả sử bạn dùng Dio, nếu dùng http thì sửa lại chút xíu
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'orderId': orderId, 'contactIds': contactIds}),
      );

      if (response.statusCode != 200) {
        throw Exception('Lỗi khi thêm liên hệ');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  Future<List<ApprovalHistoryItem>> getApprovalHistory(int orderId) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/orders/$orderId/approval-history');

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ApprovalHistoryItem.fromJson(e)).toList();
    } else {
      throw Exception('Không thể tải lịch sử phê duyệt');
    }
  }

  Future<void> requestApproval(int orderId) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/orders/$orderId/request-approval');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Gửi yêu cầu thất bại: ${response.body}');
    }
  }

  Future<void> approveOrder(int orderId, String status, {String? note}) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse(
      '$_baseUrl/orders/$orderId/approve',
    ); // Route Backend đã tạo

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'status': status, // 'Approved' hoặc 'Rejected'
        'note': note ?? '',
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Phê duyệt thất bại: ${response.body}');
    }
  }

  Future<void> deleteOrder(int id) async {
    final token = await authRepository.getToken();

    final uri = Uri.parse('$_baseUrl/orders/$id');

    final response = await http.delete(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Xóa đơn hàng thất bại');
    }
  }

  Future<void> addListProductsToOrder(
    int orderId,
    List<Map<String, dynamic>> products,
  ) async {
    final token = await authRepository.getToken();
    // Gọi vào endpoint mới .../bulk
    final uri = Uri.parse('$_baseUrl/orders/$orderId/products/bulk');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      // Gửi body dạng { "products": [...] }
      body: json.encode({'products': products}),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Thêm danh sách hàng hóa thất bại: ${response.body}');
    }
  }

  Future<void> removeOrderProduct(int orderId, int junctionId) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/orders/$orderId/products/$junctionId');

    final response = await http.delete(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Xóa hàng hóa thất bại');
    }
  }

  Future<void> addProductToOrder(int orderId, Map<String, dynamic> data) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/orders/$orderId/products');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(data),
    );

    if (response.statusCode != 201) {
      throw Exception('Thêm hàng hóa thất bại');
    }
  }

  Future<void> updateOrderProduct(
    int orderId,
    int productId,
    Map<String, dynamic> data,
  ) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/orders/$orderId/products/$productId');

    final response = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(data),
    );

    if (response.statusCode != 200) {
      throw Exception('Cập nhật hàng hóa thất bại');
    }
  }

  Future<void> updateOrder(int id, Map<String, dynamic> data) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final response = await http.put(
      Uri.parse('$_baseUrl/orders/$id'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode != 200) {
      throw Exception('Cập nhật đơn hàng thất bại');
    }
  }

  Future<Order> fetchOrderDetail(int id) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final response = await http.get(
      Uri.parse('$_baseUrl/orders/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return Order.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Lỗi tải chi tiết đơn hàng');
    }
  }

  Future<Map<String, dynamic>> fetchOrders({
    int page = 1,
    String? searchTerm,
    String? paymentStatus,
    String? deliveryStatus,
    DateTime? fromDate,
    DateTime? toDate,
    int? customerId,
    int? limit = 1,
  }) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/orders').replace(
      queryParameters: {
        'page': page.toString(),
        'limit': limit.toString(),
        if (searchTerm != null) 'search': searchTerm,
        if (paymentStatus != null) 'paymentStatus': paymentStatus,
        if (deliveryStatus != null) 'deliveryStatus': deliveryStatus,
        if (fromDate != null) 'fromDate': fromDate.toIso8601String(),
        if (toDate != null) 'toDate': toDate.toIso8601String(),
        if (customerId != null) 'customerId': customerId.toString(),
      },
    );

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return {
        'orders':
            (data['orders'] as List).map((e) => Order.fromJson(e)).toList(),
        'totalItems': data['totalItems'],
        'totalAmount': double.tryParse(data['totalAmount'].toString()) ?? 0.0,
      };
    } else {
      throw Exception('Lỗi tải đơn hàng');
    }
  }

  Future<Order> createOrder(Map<String, dynamic> orderData) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final response = await http.post(
      Uri.parse('$_baseUrl/orders'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(orderData),
    );

    if (response.statusCode == 201) {
      return Order.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Lỗi tạo đơn hàng: ${response.body}');
    }
  }
}
