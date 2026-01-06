// services/educational_activity_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/educational_activity_model.dart';
import 'auth_service.dart';

class EducationalActivityService {
  static const String baseUrl = 'https://soth-ebancong.my.id/api';

  static Future<List<EducationalActivity>> getActivities() async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      print('🔍 Fetching educational activities...');
      print('   URL: $baseUrl/educational_activitys');

      final response = await http.get(
        Uri.parse('$baseUrl/educational_activitys'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Get Activities Response:');
      print('   Status: ${response.statusCode}');
      print('   Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        // Handle different response formats
        if (jsonData['status'] == 'success' && jsonData['data'] is List) {
          final List<dynamic> activitiesData = jsonData['data'];
          final activities = activitiesData
              .map((activityJson) => EducationalActivity.fromJson(activityJson))
              .toList();

          print('✅ Successfully loaded ${activities.length} activities');
          return activities;
        } else if (jsonData['success'] == true && jsonData['data'] is List) {
          // Alternative response format
          final List<dynamic> activitiesData = jsonData['data'];
          final activities = activitiesData
              .map((activityJson) => EducationalActivity.fromJson(activityJson))
              .toList();

          print('✅ Successfully loaded ${activities.length} activities');
          return activities;
        } else {
          throw Exception('Format response tidak valid: $jsonData');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized - silakan login kembali');
      } else if (response.statusCode == 404) {
        throw Exception('Endpoint tidak ditemukan');
      } else {
        throw Exception(
          'Gagal memuat aktivitas: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('❌ Error in getActivities: $e');
      throw Exception('Gagal memuat aktivitas: $e');
    }
  }

  static Future<EducationalActivity> createActivity(
    Map<String, dynamic> data,
  ) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      print('📤 Creating educational activity...');
      print('   URL: $baseUrl/educational_activitys');
      print('   Data to send: $data');

      final response = await http.post(
        Uri.parse('$baseUrl/educational_activitys'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(data),
      );

      print('📡 Create Activity Response:');
      print('   Status: ${response.statusCode}');
      print('   Body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['status'] == 'success') {
          print('✅ Activity created successfully');
          return EducationalActivity.fromJson(jsonData['data']);
        } else if (jsonData['success'] == true) {
          // Alternative response format
          print('✅ Activity created successfully');
          return EducationalActivity.fromJson(jsonData['data']);
        } else {
          final errorMsg = jsonData['message'] ?? 'Gagal membuat aktivitas';
          print('❌ API Error: $errorMsg');
          throw Exception(errorMsg);
        }
      } else if (response.statusCode == 422) {
        // Validation errors
        final errors = json.decode(response.body);
        print('❌ Validation errors: $errors');
        String errorMessage = 'Data tidak valid';
        if (errors['errors'] is Map) {
          final errorMap = errors['errors'] as Map;
          final firstError = errorMap.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            errorMessage = firstError.first.toString();
          }
        }
        throw Exception(errorMessage);
      } else if (response.statusCode == 500) {
        // Server error
        final errorBody = json.decode(response.body);
        print('❌ Server Error 500: $errorBody');
        throw Exception(
          'Server error: ${errorBody['message'] ?? 'Internal Server Error'}',
        );
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized - silakan login kembali');
      } else {
        throw Exception(
          'Gagal membuat aktivitas: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('❌ Error in createActivity: $e');
      throw Exception('Gagal membuat aktivitas: $e');
    }
  }

  static Future<EducationalActivity> updateActivity(
    int id,
    Map<String, dynamic> data,
  ) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      print('📤 Updating educational activity ID: $id');
      print('   URL: $baseUrl/educational_activitys/$id');
      print('   Data to send: $data');

      final response = await http.put(
        Uri.parse('$baseUrl/educational_activitys/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(data),
      );

      print('📡 Update Activity Response:');
      print('   Status: ${response.statusCode}');
      print('   Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['status'] == 'success') {
          print('✅ Activity updated successfully');
          return EducationalActivity.fromJson(jsonData['data']);
        } else if (jsonData['success'] == true) {
          // Alternative response format
          print('✅ Activity updated successfully');
          return EducationalActivity.fromJson(jsonData['data']);
        } else {
          final errorMsg = jsonData['message'] ?? 'Gagal mengupdate aktivitas';
          throw Exception(errorMsg);
        }
      } else if (response.statusCode == 422) {
        // Validation errors
        final errors = json.decode(response.body);
        print('❌ Validation errors: $errors');
        throw Exception('Data tidak valid: ${errors['errors']}');
      } else if (response.statusCode == 404) {
        throw Exception('Aktivitas tidak ditemukan');
      } else if (response.statusCode == 500) {
        throw Exception('Server error: Internal Server Error');
      } else {
        throw Exception('Gagal mengupdate aktivitas: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in updateActivity: $e');
      throw Exception('Gagal mengupdate aktivitas: $e');
    }
  }

  static Future<void> deleteActivity(int id) async {
    try {
      final token = await AuthService.getToken();

      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      print('🗑️ Deleting educational activity ID: $id');
      print('   URL: $baseUrl/educational_activitys/$id');

      final response = await http.delete(
        Uri.parse('$baseUrl/educational_activitys/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Delete Activity Response:');
      print('   Status: ${response.statusCode}');
      print('   Body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Activity deleted successfully');
      } else if (response.statusCode == 404) {
        throw Exception('Aktivitas tidak ditemukan');
      } else if (response.statusCode == 500) {
        throw Exception('Server error: Internal Server Error');
      } else {
        throw Exception('Gagal menghapus aktivitas: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error in deleteActivity: $e');
      throw Exception('Gagal menghapus aktivitas: $e');
    }
  }

  // Test method untuk debugging
  static Future<void> testCreateActivity() async {
    try {
      print('🧪 Testing create activity...');

      final testData = {
        'child_id': 1,
        'title': 'Test Activity from Flutter',
        'description': 'This is a test activity',
        'date': '2024-01-01',
        'location': 'Test Location',
      };

      final activity = await createActivity(testData);
      print('✅ Test successful! Created activity: ${activity.title}');
    } catch (e) {
      print('❌ Test failed: $e');
    }
  }
}
