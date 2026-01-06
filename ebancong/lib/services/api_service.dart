import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ParentModel.dart';

class ApiService {
  final String baseUrl = 'https://soth-ebancong.my.id/api';

  Future<List<ParentModel>> getParents() async {
    final response = await http.get(Uri.parse('$baseUrl/parents'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      return data.map((json) => ParentModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load parents');
    }
  }
}
