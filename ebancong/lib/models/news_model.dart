// lib/models/news_model.dart
import 'dart:convert';

class NewsContent {
  final String type; // text, image, video
  final String value;

  NewsContent({required this.type, required this.value});

  factory NewsContent.fromJson(Map<String, dynamic> json) {
    return NewsContent(
      type: json['type'] ?? 'text',
      value: json['value'] ?? '',
    );
  }
}

class NewsModel {
  final int id;
  final String title;
  final String slug;
  final String category;
  final String subCategory;
  final String? author;
  final String excerpt;
  final String? rawContents; // string original
  final List<NewsContent> contents; // parsed dynamic content
  final String? thumbnail;
  final bool isNew;
  final String createdAt;
  final String updatedAt;

  NewsModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.category,
    required this.subCategory,
    this.author,
    required this.excerpt,
    this.rawContents,
    required this.contents,
    this.thumbnail,
    required this.isNew,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    List<NewsContent> parsedContents = [];

    if (json['contents'] != null) {
      // Coba parse JSON
      try {
        final decoded = jsonDecode(json['contents']);
        if (decoded is List) {
          parsedContents = decoded
              .map<NewsContent>((c) => NewsContent.fromJson(c))
              .toList();
        } else if (decoded is String) {
          parsedContents = [NewsContent(type: 'text', value: decoded)];
        }
      } catch (e) {
        // Jika bukan JSON, treat as plain text
        parsedContents = [NewsContent(type: 'text', value: json['contents'])];
      }
    }

    return NewsModel(
      id: json['id'],
      title: json['title'],
      slug: json['slug'],
      category: json['category'],
      subCategory: json['sub_category'],
      author: json['author'],
      excerpt: json['excerpt'],
      rawContents: json['contents'],
      contents: parsedContents,
      thumbnail: json['thumbnail'],
      isNew: json['is_new'] ?? false,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}
