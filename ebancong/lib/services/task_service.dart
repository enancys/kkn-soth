import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_model.dart';

class TaskService {
  final String baseUrl = 'https://soth-ebancong.my.id/api';

  Future<List<TaskModel>> fetchTasksByChild(int childId) async {
    final url = Uri.parse('$baseUrl/tasks?child_id=$childId');

    print('🌐 Request URL: $url');

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    );

    print('📡 Status Code: ${response.statusCode}');
    print('📦 Response Body: ${response.body}');

    if (response.statusCode == 200) {
      try {
        final body = jsonDecode(response.body);

        if (body['success'] == true) {
          if (body['data'] is List) {
            List data = body['data'];
            print('✅ Successfully fetched ${data.length} tasks');

            // Debug: Print first item to check structure
            if (data.isNotEmpty) {
              print('📋 First task: ${data[0]}');
            }

            return data.map((e) => TaskModel.fromJson(e)).toList();
          } else {
            throw Exception('Data is not a list');
          }
        } else {
          throw Exception('API error: ${body['message']}');
        }
      } catch (e) {
        print('❌ JSON Parse Error: $e');
        throw Exception('Failed to parse response: $e');
      }
    } else if (response.statusCode == 400) {
      // Jika masih 400, coba format lain
      throw Exception(
        'Bad Request: child_id mungkin diperlukan. Response: ${response.body}',
      );
    } else {
      throw Exception(
        'Failed to fetch tasks: ${response.statusCode} - ${response.body}',
      );
    }
  }
  // Di file task_service.dart tambahkan method berikut:

  Future<bool> createTask({
    required int childId,
    required String title,
    String? description,
    String? type,
    String? deadline,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/tasks');

      print('🌐 Create Task URL: $url');

      final response = await http.post(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'child_id': childId,
          'title': title,
          'description': description,
          'type': type,
          'deadline': deadline,
          'is_completed': false,
        }),
      );

      print('📡 Status Code: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body['success'] == true;
      } else {
        throw Exception('Failed to create task: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error creating task: $e');
      rethrow;
    }
  }

  Future<bool> markTaskCompleted(int taskId) async {
    final response = await http.patch(
      Uri.parse("$baseUrl/tasks/$taskId/complete"),
    );

    return response.statusCode == 200; // sesuaikan dengan response API
  }

  // Di file task_service.dart tambahkan method berikut:

  Future<bool> completeTask(int taskId) async {
    try {
      final url = Uri.parse('$baseUrl/tasks/$taskId/complete');

      print('🌐 Complete Task URL: $url');

      final response = await http.patch(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      print('📡 Status Code: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body['success'] == true;
      } else {
        throw Exception('Failed to complete task: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error completing task: $e');
      rethrow;
    }
  }


  
}
