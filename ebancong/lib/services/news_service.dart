// lib/services/news_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_model.dart';

class NewsService {
  final String baseUrl = "https://soth-ebancong.my.id/api";

  Future<List<NewsModel>> getNews({
    String? category,
    String? subCategory,
    String? search,
    int? page, // Tambahkan parameter ini
    int? perPage,
  }) async {
    final queryParams = <String, String>{};
    if (category != null) queryParams['category'] = category;
    if (subCategory != null) queryParams['sub_category'] = subCategory;
    if (search != null) queryParams['search'] = search;
      if (page != null) queryParams["page"] = page.toString();
    if (perPage != null) queryParams['per_page'] = perPage.toString();

    final uri = Uri.parse(
      '$baseUrl/news',
    ).replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> list = data['data'] ?? [];
      return list.map((json) => NewsModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load news');
    }
  }
}
