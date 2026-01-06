// user_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class UserService {
  static const String baseUrl = 'https://soth-ebancong.my.id/api/users';

  static Future<User> getFirstUser() async {
    try {
      print('🔍 Fetching data from: $baseUrl');

      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('📡 Response status: ${response.statusCode}');
      print('📦 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        print('🔍 JSON data type: ${jsonData.runtimeType}');

        // Handle response format: {"success": true, "data": [...]}
        if (jsonData['success'] == true && jsonData['data'] is List) {
          final List<dynamic> usersData = jsonData['data'];
          print('✅ Found ${usersData.length} users in data array');

          if (usersData.isNotEmpty) {
            final firstUser = usersData.first;
            print('👤 First user data: $firstUser');
            return User.fromJson(firstUser);
          } else {
            throw Exception('No users found in data array');
          }
        } else {
          throw Exception(
            'Invalid response format: missing success flag or data array',
          );
        }
      } else {
        throw Exception(
          'Failed to load user data: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('❌ Error: $e');
      throw Exception('Failed to load user data: $e');
    }
  }

  // Method untuk mendapatkan semua users
  static Future<List<User>> getUsers() async {
    try {
      print('🔍 Fetching all users from: $baseUrl');

      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('📡 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['success'] == true && jsonData['data'] is List) {
          final List<dynamic> usersData = jsonData['data'];
          return usersData.map((userJson) => User.fromJson(userJson)).toList();
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        throw Exception('Failed to load users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load users: $e');
    }
  }

  // Method untuk mendapatkan user by ID
  static Future<User> getUserData(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['success'] == true &&
            jsonData['data'] is Map<String, dynamic>) {
          return User.fromJson(jsonData['data']);
        } else {
          throw Exception('Invalid response format for user $userId');
        }
      } else {
        throw Exception('Failed to load user data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load user data: $e');
    }
  }
}
