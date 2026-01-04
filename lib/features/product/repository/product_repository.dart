import 'dart:convert';

import 'package:crm_flutter_app/auth/repository/auth_repository.dart';
import 'package:crm_flutter_app/features/product/model/product_model.dart';
import 'package:http/http.dart' as http;

class ProductRepository {
  final AuthRepository authRepository;
  final String _baseUrl = 'http://192.168.1.17:8000/api';

  ProductRepository({required this.authRepository});

  Future<Product> updateProduct(int id, Map<String, dynamic> data) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final uri = Uri.parse('$_baseUrl/products/$id');
    final response = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(data),
    );

    if (response.statusCode == 200) {
      return Product.fromJson(json.decode(response.body));
    } else {
      final errorData = json.decode(response.body);
      throw Exception('Cập nhật thất bại: ${errorData['message']}');
    }
  }

  // --- HÀM MỚI: XÓA ---
  Future<void> deleteProduct(int id) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final uri = Uri.parse('$_baseUrl/products/$id');
    final response = await http.delete(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      final errorData = json.decode(response.body);
      throw Exception('Xóa thất bại: ${errorData['message']}');
    }
  }

  Future<Product> fetchProductDetail(int id) async {
    try {
      final token = await authRepository.getToken();
      if (token == null) throw Exception('Chưa đăng nhập');

      final uri = Uri.parse('$_baseUrl/products/$id');
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json; charset=UTF-D',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return Product.fromJson(json.decode(response.body));
      } else {
        throw Exception('Tải chi tiết hàng hóa thất bại');
      }
    } catch (e) {
      print('Parse error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchProducts({
    int page = 1,
    int limit = 20,
    String? searchTerm,
    bool? inStockOnly,
  }) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      if (searchTerm != null && searchTerm.isNotEmpty) 'search': searchTerm,
      if (inStockOnly == true) 'inStockOnly': 'true',
    };

    final uri = Uri.parse(
      '$_baseUrl/products',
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
      final List<Product> products =
          (data['products'] as List)
              .map((item) => Product.fromJson(item))
              .toList();

      return {
        'totalItems': data['totalItems'],
        'products': products,
        'currentPage': data['currentPage'],
        'totalPages': data['totalPages'],
      };
    } else {
      throw Exception('Tải danh sách hàng hóa thất bại');
    }
  }

  Future<Product> createProduct(Map<String, dynamic> data) async {
    final token = await authRepository.getToken();
    if (token == null) throw Exception('Chưa đăng nhập');

    final uri = Uri.parse('$_baseUrl/products');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(data),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final responseData = jsonDecode(response.body);

      // Backend có thể trả về contact trực tiếp hoặc trong 1 key
      final productData =
          responseData is Map && responseData.containsKey('products')
              ? responseData['products']
              : responseData;

      print(
        '✅ [ProductRepository] Contact created: ${productData['full_name']}',
      );

      return Product.fromJson(productData);
    } else if (response.statusCode != 201) {
      final errorData = json.decode(response.body);
      throw Exception('Tạo hàng hóa thất bại: ${errorData['message']}');
    } else {
      print(
        '❌ [ProductRepository] Error ${response.statusCode}: ${response.body}',
      );
      try {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Lỗi khi tạo hàng hóa.');
      } catch (e) {
        throw Exception('Lỗi khi tạo hàng hóa (Code: ${response.statusCode}).');
      }
    }
  }
}
