// services/children_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/childern_model.dart';
import 'auth_service.dart';

class ChildrenService {
  static const String baseUrl = "https://soth-ebancong.my.id/api";

  Future<void> loadParentId() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final res = await http.get(
      Uri.parse("$baseUrl/my-parent"),
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    final data = jsonDecode(res.body);

      if (data['success'] == true && data['data'] != null) {
        prefs.setInt('parent_id', data['data']['id']);
      }
  }

  static Future<List<Child>> fetchChildren() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      throw Exception("Token tidak ditemukan. Harap login kembali.");
    }

    final res = await http.get(
      Uri.parse("$baseUrl/my-children"),
      headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
    );

    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);

      // Data kosong tapi success → return array kosong
      if (json['data'] == null) return [];

      final List children = json['data'];

      return children.map((item) => Child.fromJson(item)).toList();
    } else if (res.statusCode == 401) {
      throw Exception("Unauthorized: Token tidak valid atau expired.");
    } else {
      throw Exception("Gagal mengambil data anak (status: ${res.statusCode}).");
    }
  }

  // ⭐⭐ TAMBAHKAN METHOD INI ⭐⭐
  static Future<List<Map<String, dynamic>>> getChildren() async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final response = await http.get(
        Uri.parse("$baseUrl/my-children"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 ChildrenService Response Status: ${response.statusCode}');
      print('📦 ChildrenService Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        // Handle different response formats
        if (jsonData['success'] == true) {
          if (jsonData['data'] is List) {
            final List<dynamic> childrenData = jsonData['data'];
            final result = childrenData.map((child) {
              if (child is Map<String, dynamic>) {
                return child;
              } else {
                return {'id': 0, 'name': 'Unknown'};
              }
            }).toList();

            print('✅ Found ${result.length} children');
            return result;
          } else {
            throw Exception('Data children bukan array');
          }
        } else if (jsonData['status'] == 'success') {
          // Alternative response format
          if (jsonData['data'] is List) {
            final List<dynamic> childrenData = jsonData['data'];
            return childrenData
                .map((child) => Map<String, dynamic>.from(child))
                .toList();
          } else {
            throw Exception('Format response tidak valid');
          }
        } else {
          throw Exception('API returned error: ${jsonData['message']}');
        }
      } else {
        throw Exception('Gagal memuat data anak: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in ChildrenService.getChildren: $e');
      throw Exception('Gagal memuat data anak: $e');
    }
  }

  // Optional: Method untuk mendapatkan semua children (bukan hanya my-children)
  static Future<List<Map<String, dynamic>>> getAllChildren() async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final response = await http.get(
        Uri.parse("$baseUrl/childrens"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['data'] is List) {
          final List<dynamic> childrenData = jsonData['data'];
          return childrenData
              .map((child) => Map<String, dynamic>.from(child))
              .toList();
        } else {
          throw Exception('Format response tidak valid');
        }
      } else {
        throw Exception('Gagal memuat semua data anak: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal memuat semua data anak: $e');
    }
  }
}
