import 'dart:convert';

import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:http/http.dart' as http;

class LocationRepository {
  final String _baseUrl = 'http://192.168.1.17:8000/api/locations';

  Future<List<Country>> fetchCountries() async {
    final response = await http.get(Uri.parse('$_baseUrl/countries'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Country.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load countries');
    }
  }

  Future<List<Province>> fetchProvinces(int countryId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/provinces/$countryId'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Province.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load province');
    }
  }

  Future<List<Ward>> fetchWards(int provinceId) async {
    final response = await http.get(Uri.parse('$_baseUrl/wards/$provinceId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Ward.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load ward');
    }
  }
}
