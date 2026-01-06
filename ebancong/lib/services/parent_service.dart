// services/parent_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ParentService {
  static const String baseUrl = 'https://soth-ebancong.my.id/api';

  // Method untuk mendapatkan parent yang sedang login
  static Future<Map<String, dynamic>> getMyParent() async {
    try {
      // Ambil token dari AuthService
      final token = await AuthService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan, silakan login kembali');
      }

      print('🔍 Fetching my parent from: $baseUrl/my-parent');

      final response = await http.get(
        Uri.parse('$baseUrl/my-parent'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response status: ${response.statusCode}');
      print('📦 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['success'] == true) {
          print('✅ Successfully fetched parent data');
          return jsonData['data']; // Return parent data
        } else {
          throw Exception(
            'API returned success: false - ${jsonData['message']}',
          );
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized - silakan login kembali');
      } else if (response.statusCode == 404) {
        throw Exception('Data orang tua tidak ditemukan');
      } else {
        throw Exception('Gagal memuat data: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in ParentService.getMyParent: $e');
      throw Exception('Gagal memuat data orang tua: $e');
    }
  }

  // Method untuk mendapatkan semua parents (fallback)
  static Future<List<dynamic>> getAllParents() async {
    try {
      final token = await AuthService.getToken();

      print('🔍 Fetching all parents from: $baseUrl/parents');

      final response = await http.get(
        Uri.parse('$baseUrl/parents'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Response status: ${response.statusCode}');
      print('📦 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['data'] is List) {
          print('✅ Successfully fetched ${jsonData['data'].length} parents');
          return jsonData['data'];
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        throw Exception('Failed to load parents: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in ParentService.getAllParents: $e');
      throw Exception('Gagal memuat data parents: $e');
    }
  }
}
