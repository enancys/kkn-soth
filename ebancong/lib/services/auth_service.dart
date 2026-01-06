// auth_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  // Get saved token
  static Future<String?> getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Get saved user data
  // auth_service.dart - Update getUser method
  static Future<Map<String, dynamic>?> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Debug: List semua key yang ada
      final allKeys = prefs.getKeys();
      print('🔑 All SharedPreferences keys: $allKeys');

      // Coba ambil dari key 'user' (format baru)
      final userString = prefs.getString('user');
      if (userString != null) {
        try {
          final userData = jsonDecode(userString);
          print('✅ User data found in "user" key: $userData');
          return userData;
        } catch (e) {
          print('❌ Error decoding user from "user" key: $e');
        }
      }

      // Fallback: Construct user object dari key-key individual (format lama)
      final userId = prefs.getInt('user_id');
      final userEmail = prefs.getString('user_email');
      final userName = prefs.getString('user_name');
      final parentId = prefs.getInt('parent_id');

      if (userId != null) {
        final userData = {
          'id': userId,
          'email': userEmail ?? '',
          'name': userName ?? '',
          if (parentId != null) 'parent': {'id': parentId},
        };

        print('✅ User data constructed from individual keys: $userData');
        return userData;
      }

      print('❌ No user data found in any format');
      return null;
    } catch (e) {
      print('❌ Error getting user: $e');
      return null;
    }
  }

  // Logout function
  static Future<void> logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
    await prefs.remove('isLoggedIn');
    await prefs.remove('loginTime');
  }

  // Check if token is expired (optional)
  static Future<bool> isTokenExpired() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final loginTimeString = prefs.getString('loginTime');

    if (loginTimeString != null) {
      final loginTime = DateTime.parse(loginTimeString);
      final now = DateTime.now();
      final difference = now.difference(loginTime);

      // Token expired setelah 7 hari (sesuaikan dengan backend)
      return difference.inDays > 7;
    }

    return true;
  }

  // Tambahkan method ini di auth_service.dart

  // Get parent ID
  static Future<int?> getParentId() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      print('🔍 Getting parent_id from SharedPreferences...');
      print('   All keys: ${prefs.getKeys()}');

      // Coba ambil parent_id langsung
      final parentId = prefs.getInt('parent_id');

      if (parentId != null && parentId > 0) {
        print('✅ Found parent_id directly: $parentId');
        return parentId;
      }

      // Fallback: Cek dari user data
      final userData = await getUser();
      if (userData != null) {
        // Coba berbagai format
        if (userData['parent_id'] != null) {
          final id = int.tryParse(userData['parent_id'].toString());
          if (id != null && id > 0) {
            print('✅ Found parent_id in user data: $id');
            // Save untuk penggunaan selanjutnya
            await prefs.setInt('parent_id', id);
            return id;
          }
        }

        if (userData['parent'] != null && userData['parent']['id'] != null) {
          final id = int.tryParse(userData['parent']['id'].toString());
          if (id != null && id > 0) {
            print('✅ Found parent_id in parent object: $id');
            await prefs.setInt('parent_id', id);
            return id;
          }
        }
      }

      print('❌ No parent_id found anywhere');
      return null;
    } catch (e) {
      print('❌ Error getting parent_id: $e');
      return null;
    }
  }

  // Save parent ID
  static Future<void> saveParentId(int parentId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('parent_id', parentId);
      print('✅ Saved parent_id: $parentId');
    } catch (e) {
      print('❌ Error saving parent_id: $e');
    }
  }
}
