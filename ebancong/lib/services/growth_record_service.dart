// lib/services/growth_record_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/growth_record_model.dart';

class GrowthRecordService {
  final String baseUrl = "https://soth-ebancong.my.id/api";

  void _logRequest(String method, String url, dynamic body) {
    print('=== HTTP REQUEST ===');
    print('Method: $method');
    print('URL: $url');
    if (body != null) {
      print('Body: ${jsonEncode(body)}');
    }
    print('===================\n');
  }

  void _logResponse(int statusCode, String body) {
    print('=== HTTP RESPONSE ===');
    print('Status: $statusCode');
    print('Body: $body');
    print('====================\n');
  }

  Future<List<GrowthRecordModel>> getGrowthRecords(int childId) async {
    final url = Uri.parse('$baseUrl/growth_records?child_id=$childId');
    _logRequest('GET', url.toString(), null);

    final response = await http.get(url);

    _logResponse(response.statusCode, response.body);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('Parsed data: $data');

      if (data['success'] == true) {
        final List<dynamic> list = data['data'] ?? [];
        print('Found ${list.length} records');
        return list.map((json) => GrowthRecordModel.fromJson(json)).toList();
      } else {
        print('API returned success: false');
        throw Exception(data['message'] ?? 'API returned success: false');
      }
    }
    throw Exception('Failed to load growth records: ${response.statusCode}');
  }

  // VERSI 1: Return bool (sesuai dengan UI yang ada)
  Future<bool> createGrowthRecord({
    required int childId,
    required String date,
    required double weight,
    required double height,
    double? headCircumference,
  }) async {
    final url = Uri.parse('$baseUrl/growth_records');

    final Map<String, dynamic> body = {
      "child_id": childId,
      "date": date,
      "weight": weight,
      "height": height,
    };

    if (headCircumference != null) {
      body["head_circumference"] = headCircumference;
    }


    print('\n📤 Sending POST to: $url');
    print('📦 Body: ${json.encode(body)}');

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: json.encode(body),
      );

      print('📥 Response Status: ${response.statusCode}');

      // Log response body pertama 500 karakter saja
      final responseBody = response.body;
      print(
        '📥 Response Body (first 500 chars): ${responseBody.length > 500 ? responseBody.substring(0, 500) + '...' : responseBody}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final data = json.decode(responseBody);
          return data['success'] == true;
        } catch (e) {
          print('❌ JSON Parse Error: $e');
          // Jika bukan JSON, coba cek apakah ada indikator sukses dalam teks
          if (responseBody.toLowerCase().contains('success') ||
              responseBody.contains('created')) {
            return true;
          }
          return false;
        }
      } else if (response.statusCode == 500) {
        print('💥 SERVER ERROR 500');
        print('💥 Check server logs for details');
        print('💥 Possible causes:');
        print('   1. Database connection failed');
        print('   2. Validation error on server');
        print('   3. Missing required fields');
        print('   4. Foreign key constraint (child_id not exist)');

        // Coba parse error jika ada
        try {
          final errorData = json.decode(responseBody);
          print(
            '💥 Server error message: ${errorData['message'] ?? 'No message'}',
          );
        } catch (_) {}

        return false;
      } else {
        print('❌ HTTP Error: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('💥 Network Exception: $e');
      rethrow;
    }
  }

  // VERSI 2: Atau pertahankan method lama dengan optional parameters
  Future<GrowthRecordModel> addGrowthRecord({
    required int childId,
    required String date,
    required double weight,
    required double height,
    double? headCircumference,
    String? notes,
  }) async {
    final url = Uri.parse('$baseUrl/growth_records');

    // Build request body
    final Map<String, dynamic> body = {
      "child_id": childId,
      "date": date,
      "weight": weight,
      "height": height,
    };

    // Tambahkan field opsional jika ada
    if (headCircumference != null) {
      body["head_circumference"] = headCircumference;
    }

    if (notes != null && notes.isNotEmpty) {
      body["notes"] = notes;
    }

    _logRequest('POST', url.toString(), body);

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode(body),
    );

    _logResponse(response.statusCode, response.body);

    print('Status code: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['success'] == true) {
        return GrowthRecordModel.fromJson(data['data']);
      }
    }
    throw Exception('Failed to add growth record: ${response.statusCode}');
  }
}
