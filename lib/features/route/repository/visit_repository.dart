import 'dart:convert';
import 'package:crm_flutter_app/features/route/model/visit_model.dart';
import 'package:http/http.dart' as http;
import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:intl/intl.dart';

class VisitRepository {
  final AuthRepository authRepository;
  // Thay đổi URL base của bạn
  final String _baseUrl = 'http://192.168.1.17:8000/api';

  VisitRepository({required this.authRepository});

  Future<Map<String, dynamic>> getRouteStats() async {
    final token = await authRepository.getToken(); // Hàm lấy token của bạn
    final response = await http.get(
      Uri.parse('$_baseUrl/visits/stats'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json['data'];
    } else {
      throw Exception('Failed to load stats');
    }
  }

  Future<List<Visit>> getVisitedList({
    required DateTime date,
    int? userId,
  }) async {
    final token = await authRepository.getToken();

    // Format ngày gửi lên server: yyyy-MM-dd
    final dateStr = DateFormat('yyyy-MM-dd').format(date);

    Map<String, String> queryParams = {'date': dateStr, 'status': 'CheckOut'};

    // Nếu có userId (xem lịch sử của nhân viên) thì gửi kèm
    if (userId != null) {
      queryParams['userId'] = userId.toString();
    }

    final uri = Uri.parse(
      '$_baseUrl/visits',
    ).replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      // Giả sử API trả về dạng: { "data": [ ...list visits... ] }
      // Hoặc trả về trực tiếp List: [ ... ]
      List<dynamic> listJson = [];
      if (data is List) {
        listJson = data;
      } else if (data['data'] != null && data['data'] is List) {
        listJson = data['data'];
      }

      return listJson.map((json) => Visit.fromJson(json)).toList();
    } else {
      print("❌ Lỗi lấy danh sách visit: ${response.body}");
      throw Exception('Không thể tải danh sách ghé thăm');
    }
  }

  Future<Map<String, dynamic>> getVisitDetail(int visitId) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/visits/$visitId');

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      // Trả về Map JSON thô để Screen tự xử lý
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      print("❌ Lỗi API (${response.statusCode}): ${response.body}");
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['message'] ?? 'Tải chi tiết thất bại');
    }
  }

  // Gọi API Check-in, trả về ID của lượt ghé thăm
  Future<int> checkIn({
    required int customerId,
    required double latitude,
    required double longitude,
    required int batteryLevel,
    required double distance,
  }) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/visits/check-in');

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'customerId': customerId,
        'latitude': latitude,
        'longitude': longitude,
        'batteryLevel': batteryLevel,
        'distance': distance,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data['id']; // Trả về visitId
    } else {
      throw Exception('Check-in thất bại: ${response.body}');
    }
  }

  // 2. API Check-out
  Future<void> checkOut({
    required int visitId,
    required double latitude,
    required double longitude,
    required String note,
    required String? visitType,
    required bool isShopOpen,
    required List<String> imagePaths, // List đường dẫn file trên máy
    required List<Map<String, dynamic>> inventories,
  }) async {
    final token = await authRepository.getToken();
    final uri = Uri.parse('$_baseUrl/visits/$visitId/check-out');

    // 1. Dùng MultipartRequest thay vì post thông thường
    var request = http.MultipartRequest('POST', uri);

    // 2. Thêm Headers
    request.headers.addAll({
      'Authorization': 'Bearer $token',
      // 'Content-Type': 'multipart/form-data', // Thư viện tự động thêm cái này, không cần add thủ công
    });

    // 3. Thêm các trường Text (Fields)
    // Lưu ý: Multipart chỉ nhận value là String, nên các số/boolean phải .toString()
    request.fields['latitude'] = latitude.toString();
    request.fields['longitude'] = longitude.toString();
    request.fields['note'] = note;
    if (visitType != null) {
      request.fields['type'] = visitType;
    }
    request.fields['isShopOpen'] = isShopOpen.toString();

    // 4. Xử lý Inventories (List Object -> String JSON)
    // Backend của bạn đã có code: JSON.parse(inventories), nên gửi chuỗi là đúng.
    request.fields['inventories'] = jsonEncode(inventories);

    // 5. Thêm File Ảnh
    // Backend của bạn dùng req.files (array), thường key là 'images' (tùy cấu hình multer)
    if (imagePaths.isNotEmpty) {
      for (var path in imagePaths) {
        if (path.isNotEmpty) {
          // Tạo MultipartFile từ đường dẫn
          var file = await http.MultipartFile.fromPath(
            'images', // Key này phải khớp với upload.array('images') bên Node.js
            path,
          );
          request.files.add(file);
        }
      }
    }

    // 6. Gửi Request
    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        print("Check-out thành công: ${response.body}");
      } else {
        throw Exception(
          'Check-out thất bại: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }
}
